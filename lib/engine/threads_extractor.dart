import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/state/debug_log_service.dart';

/// Pure-Dart extractor for public Threads (`threads.com` / `threads.net`) posts.
///
/// `yt-dlp` does not currently ship a built-in Threads extractor and falls back
/// to its generic extractor, which often fails on Threads post URLs.
/// This extractor queries the public `/embed` and canonical post pages using
/// standard browser navigation headers (plus optional user-supplied `cookies.txt`
/// and proxy settings, with a Desktop HTTP/2 `curl` fallback) and parses
/// embedded JSON `video_versions`, `<video>`/`<source>` tags, OpenGraph tags,
/// and escaped CDN `.mp4` URLs.
class ThreadsExtractor {
  ThreadsExtractor({
    this.dio,
    this.enableCurlFallback = true,
  });

  final Dio? dio;
  final bool enableCurlFallback;

  static final RegExp _postPathRegex = RegExp(
    r'/(?:@([^/]+)/post|t)/([A-Za-z0-9_-]+)',
    caseSensitive: false,
  );

  static bool isThreadsUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    return host == 'threads.com' ||
        host.endsWith('.threads.com') ||
        host == 'threads.net' ||
        host.endsWith('.threads.net');
  }

  /// Strips tracking query parameters (such as `?xmt=...&slof=1`) and extracts
  /// `(username, shortcode)` if present.
  static ({String? username, String? shortcode, String cleanUrl}) parseUrl(
    String rawUrl,
  ) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) {
      return (username: null, shortcode: null, cleanUrl: rawUrl.trim());
    }
    final cleanUri = Uri(
      scheme: 'https',
      host: 'www.threads.com',
      path: uri.path.endsWith('/') && uri.path.length > 1
          ? uri.path.substring(0, uri.path.length - 1)
          : uri.path,
    );
    final match = _postPathRegex.firstMatch(cleanUri.path);
    return (
      username: match?.group(1),
      shortcode: match?.group(2),
      cleanUrl: cleanUri.toString(),
    );
  }

  /// Parses a Netscape-format `cookies.txt` string and returns a `Cookie`
  /// header value containing cookies relevant to Threads / Instagram.
  static String? parseNetscapeCookies(
    String content, {
    List<String> allowedDomains = const [
      'threads.com',
      'threads.net',
      'instagram.com',
    ],
  }) {
    final pairs = <String, String>{};
    for (final rawLine in const LineSplitter().convert(content)) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final normalized =
          line.startsWith('#HttpOnly_') ? line.substring(10) : line;
      if (normalized.startsWith('#')) continue;
      final parts = normalized.split('\t');
      if (parts.length < 7) continue;
      final domain = parts[0].toLowerCase().replaceFirst(RegExp(r'^\.'), '');
      final name = parts[5].trim();
      final value = parts[6].trim();
      if (name.isEmpty) continue;
      final matchesDomain = allowedDomains.any(
        (d) => domain == d || domain.endsWith('.$d'),
      );
      if (matchesDomain) {
        pairs[name] = value;
      }
    }
    if (pairs.isEmpty) return null;
    return pairs.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  Dio _buildDio(String? proxyUrl) {
    final existing = dio;
    if (existing != null && (proxyUrl == null || proxyUrl.trim().isEmpty)) {
      return existing;
    }
    final instance = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 25),
      ),
    );
    final trimmedProxy = proxyUrl?.trim();
    if (trimmedProxy != null && trimmedProxy.isNotEmpty) {
      final proxyUri = Uri.tryParse(trimmedProxy);
      if (proxyUri != null && proxyUri.host.isNotEmpty) {
        final hostPort = proxyUri.hasPort
            ? '${proxyUri.host}:${proxyUri.port}'
            : proxyUri.host;
        instance.httpClientAdapter = IOHttpClientAdapter(
          createHttpClient: () {
            final client = HttpClient();
            client.findProxy = (_) => 'PROXY $hostPort';
            return client;
          },
        );
      }
    }
    return instance;
  }

  Future<Map<String, String>> _buildHeaders(String? cookiesFile) async {
    final headers = Map<String, String>.from(_defaultHeaders);
    final path = cookiesFile?.trim();
    if (path != null && path.isNotEmpty) {
      try {
        final file = File(path);
        if (await file.exists()) {
          final content = await file.readAsString();
          final cookieHeader = parseNetscapeCookies(content);
          if (cookieHeader != null && cookieHeader.isNotEmpty) {
            headers['Cookie'] = cookieHeader;
          }
        }
      } catch (_) {
        // Ignore unreadable cookies file; proceed with public headers.
      }
    }
    return headers;
  }

  /// Fetches and parses a Threads post into a standard [MediaInfo].
  Future<MediaInfo> extract(
    String rawUrl, {
    String? cookiesFile,
    String? proxyUrl,
  }) async {
    final logger = DebugLogService.instance;
    final dioClient = _buildDio(proxyUrl);
    final headers = await _buildHeaders(cookiesFile);
    var parsed = parseUrl(rawUrl);

    logger.logDiagnostic(
      'THREADS',
      'extract start: cleanUrl=${parsed.cleanUrl} '
          'user=${parsed.username ?? "-"} shortcode=${parsed.shortcode ?? "-"} '
          'hasCookiesHeader=${headers.containsKey("Cookie")} '
          'hasProxy=${proxyUrl != null && proxyUrl.trim().isNotEmpty}',
    );

    // Follow short /share/ links to get the canonical post path.
    if (parsed.shortcode == null) {
      try {
        final headRes = await dioClient.get<String>(
          parsed.cleanUrl,
          options: Options(
            headers: headers,
            followRedirects: true,
            receiveTimeout: const Duration(seconds: 15),
            validateStatus: (s) => s != null && s < 500,
          ),
        );
        final finalUrl = headRes.realUri.toString();
        logger.logDiagnostic(
          'THREADS',
          'redirect probe: status=${headRes.statusCode} finalUrl=$finalUrl',
        );
        if (finalUrl.isNotEmpty) {
          parsed = parseUrl(finalUrl);
        }
      } catch (e) {
        logger.logDiagnostic('THREADS', 'redirect probe error: $e');
      }
    }

    final candidateUrls = <String>[
      if (parsed.username != null && parsed.shortcode != null) ...[
        'https://www.threads.com/@${parsed.username}/post/${parsed.shortcode}/embed',
        'https://www.threads.net/@${parsed.username}/post/${parsed.shortcode}/embed',
      ] else if (parsed.shortcode != null) ...[
        'https://www.threads.com/t/${parsed.shortcode}/embed',
        'https://www.threads.net/t/${parsed.shortcode}/embed',
      ],
      parsed.cleanUrl,
      if (parsed.cleanUrl.contains('threads.com'))
        parsed.cleanUrl.replaceFirst('threads.com', 'threads.net'),
    ];

    final diagnostics = <String>[];
    var sawNetworkError = false;
    var sawLoginWall = false;
    var sawRateLimit = false;

    for (final target in candidateUrls) {
      // 1. Try Dart Dio first.
      try {
        final res = await dioClient.get<String>(
          target,
          options: Options(
            headers: headers,
            followRedirects: true,
            receiveTimeout: const Duration(seconds: 25),
            validateStatus: (s) => s != null && s < 500,
          ),
        );
        final html = res.data ?? '';
        final status = res.statusCode ?? 0;
        final finalUri = res.realUri.toString();
        final contentType = res.headers.value('content-type') ?? '-';
        if (status == 429) {
          sawRateLimit = true;
          logger.logDiagnostic(
            'THREADS',
            'dio RATE_LIMITED target=$target status=429 final=$finalUri '
                'len=${html.length} (stopping further requests to avoid extending rate limit)',
          );
          diagnostics.add('dio(429, len=${html.length})');
          break;
        }
        if (html.isNotEmpty) {
          final info = parseHtml(
            html,
            originalUrl: parsed.cleanUrl,
            shortcode: parsed.shortcode,
            fallbackUsername: parsed.username,
          );
          if (info != null) {
            logger.logDiagnostic(
              'THREADS',
              'dio SUCCESS target=$target status=$status len=${html.length} '
                  'formats=${info.videoFormats.length} playlist=${info.isPlaylist}',
            );
            return info;
          }
          if (_looksLikeLoginWall(html, finalUri)) {
            sawLoginWall = true;
          }
          final summary = _summarizeHtml(html);
          logger.logDiagnostic(
            'THREADS',
            'dio MISS target=$target status=$status final=$finalUri '
                'ct=$contentType len=${html.length} $summary',
          );
          diagnostics.add('dio($status, len=${html.length})');
        } else {
          logger.logDiagnostic(
            'THREADS',
            'dio EMPTY target=$target status=$status final=$finalUri ct=$contentType',
          );
          diagnostics.add('dio($status, empty)');
        }
      } catch (e) {
        sawNetworkError = true;
        final errText = e is DioException
            ? 'DioException(${e.type}, status=${e.response?.statusCode}, msg=${e.message}, err=${e.error})'
            : e.toString();
        logger.logDiagnostic('THREADS', 'dio ERROR target=$target $errText');
        diagnostics.add('dio(err=${e.runtimeType})');
      }
    }

    // 2. On Desktop, fall back to system `curl` (native HTTP/2 + system TLS +
    //    system CA bundle + proxy env vars) in case Meta's edge rejects HTTP/1.1.
    //    Skip if already explicitly HTTP 429 rate-limited.
    if (!sawRateLimit &&
        enableCurlFallback &&
        (Platform.isLinux || Platform.isMacOS || Platform.isWindows)) {
      for (final target in candidateUrls) {
        final html = await _fetchWithCurl(
          target,
          headers: headers,
          proxyUrl: proxyUrl,
        );
        if (html != null && html.isNotEmpty) {
          final info = parseHtml(
            html,
            originalUrl: parsed.cleanUrl,
            shortcode: parsed.shortcode,
            fallbackUsername: parsed.username,
          );
          if (info != null) {
            logger.logDiagnostic(
              'THREADS',
              'curl SUCCESS target=$target len=${html.length} '
                  'formats=${info.videoFormats.length} playlist=${info.isPlaylist}',
            );
            return info;
          }
          if (_looksLikeLoginWall(html, target)) {
            sawLoginWall = true;
          }
          final summary = _summarizeHtml(html);
          logger.logDiagnostic(
            'THREADS',
            'curl MISS target=$target len=${html.length} $summary',
          );
          diagnostics.add('curl(len=${html.length})');
        }
      }
    }

    final diagSummary = diagnostics.take(6).join(', ');
    if (sawRateLimit) {
      logger.logDiagnostic('THREADS', 'FAIL rateLimited: $diagSummary');
      throw EngineException(
        AppErrorCode.rateLimited,
        'Threads returned HTTP 429 Too Many Requests ($diagSummary). '
        'Import logged-in cookies.txt in Settings or retry later / via proxy.',
      );
    }
    if (sawLoginWall) {
      logger.logDiagnostic('THREADS', 'FAIL loginRequired: $diagSummary');
      throw EngineException(
        AppErrorCode.loginRequired,
        'Threads post requires login or cookies.txt ($diagSummary).',
      );
    }
    if (sawNetworkError && diagnostics.every((d) => d.contains('err='))) {
      logger.logDiagnostic('THREADS', 'FAIL network: $diagSummary');
      throw EngineException(
        AppErrorCode.network,
        'Unable to reach Threads ($diagSummary).',
      );
    }
    logger.logDiagnostic('THREADS', 'FAIL unavailable: $diagSummary');
    throw EngineException(
      AppErrorCode.unavailable,
      'Could not extract public video from Threads post ($diagSummary).',
    );
  }

  static String _summarizeHtml(String html) {
    final titleMatch = RegExp(
      r'<title[^>]*>(.*?)</title>',
      dotAll: true,
      caseSensitive: false,
    ).firstMatch(html);
    final title = (titleMatch?.group(1) ?? '-')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final safeTitle = title.length > 80 ? '${title.substring(0, 80)}…' : title;
    final hasVideo = html.contains('<video');
    final hasSource = html.contains('<source');
    final hasVv = html.contains('video_versions');
    final hasThreadItems = html.contains('thread_items');
    final hasOgVideo = html.contains('og:video');
    final hasOgTitle = html.contains('og:title');
    final hasMp4 = html.contains('.mp4');
    final jsonScripts = RegExp(
      r'<script[^>]*type="application/json"',
      caseSensitive: false,
    ).allMatches(html).length;
    final ogTitle = _extractMetaContent(html, 'og:title') ?? '-';
    final safeOgTitle =
        ogTitle.length > 80 ? '${ogTitle.substring(0, 80)}…' : ogTitle;
    return 'title="$safeTitle" ogTitle="$safeOgTitle" '
        'flags(video=$hasVideo,source=$hasSource,vv=$hasVv,'
        'threadItems=$hasThreadItems,ogVideo=$hasOgVideo,'
        'ogTitle=$hasOgTitle,mp4=$hasMp4,jsonScripts=$jsonScripts)';
  }

  static bool _looksLikeLoginWall(String html, String finalUrl) {
    if (finalUrl.contains('/login')) return true;
    final lower = html.toLowerCase();
    return lower.contains('log in to threads') &&
        !lower.contains('video_versions') &&
        !lower.contains('<video');
  }

  Future<String?> _fetchWithCurl(
    String url, {
    required Map<String, String> headers,
    String? proxyUrl,
  }) async {
    final logger = DebugLogService.instance;
    try {
      final args = <String>[
        '-sS',
        '-L',
        '--compressed',
        '--max-time',
        '25',
      ];
      final trimmedProxy = proxyUrl?.trim();
      if (trimmedProxy != null && trimmedProxy.isNotEmpty) {
        args.addAll(['--proxy', trimmedProxy]);
      }
      for (final entry in headers.entries) {
        args.addAll(['-H', '${entry.key}: ${entry.value}']);
      }
      args.add(url);

      final result = await Process.run(
        Platform.isWindows ? 'curl.exe' : 'curl',
        args,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      final out = result.stdout as String;
      final err = (result.stderr as String).trim();
      if (result.exitCode == 0 && out.isNotEmpty) {
        return out;
      }
      logger.logDiagnostic(
        'THREADS',
        'curl FAILED target=$url exit=${result.exitCode} len=${out.length} '
            'stderr=${err.length > 240 ? err.substring(0, 240) : err}',
      );
    } catch (e) {
      logger.logDiagnostic('THREADS', 'curl EXCEPTION target=$url $e');
    }
    return null;
  }

  /// Parses Threads HTML (embed page or full post page) into [MediaInfo].
  static MediaInfo? parseHtml(
    String html, {
    required String originalUrl,
    String? shortcode,
    String? fallbackUsername,
  }) {
    // 1. Parse embedded JSON scripts (`<script type="application/json"...>`)
    final jsonMedia = _extractFromEmbeddedJson(
      html,
      originalUrl: originalUrl,
      shortcode: shortcode,
      fallbackUsername: fallbackUsername,
    );
    if (jsonMedia != null) return jsonMedia;

    // 2. Parse direct <video> / <source> tags (common on public /embed HTML)
    final videoUrls = _extractVideoTagUrls(html);
    final ogTitle = _extractMetaContent(html, 'og:title');
    final ogImage = _extractMetaContent(html, 'og:image');
    final ogVideo = _extractMetaContent(html, 'og:video:secure_url') ??
        _extractMetaContent(html, 'og:video');

    if (ogVideo != null && ogVideo.isNotEmpty && !videoUrls.contains(ogVideo)) {
      videoUrls.add(ogVideo);
    }

    // 3. Resilient fallback: extract escaped CDN `.mp4` URLs from raw HTML/JSON
    //    in case Meta changes the outer JSON wrapper structure.
    if (videoUrls.isEmpty) {
      videoUrls.addAll(_extractEscapedMp4Urls(html));
    }

    if (videoUrls.isEmpty) return null;

    final title = _cleanTitle(
      ogTitle,
      fallbackUsername: fallbackUsername,
      shortcode: shortcode,
    );

    if (videoUrls.length > 1) {
      return MediaInfo(
        id: shortcode ?? originalUrl,
        url: originalUrl,
        title: title,
        uploader: fallbackUsername != null ? '@$fallbackUsername' : null,
        thumbnailUrl: ogImage,
        isPlaylist: true,
        entries: [
          for (var i = 0; i < videoUrls.length; i++)
            PlaylistEntry(
              id: '${shortcode ?? 'threads'}_${i + 1}',
              url: videoUrls[i],
              title: '$title (${i + 1})',
              thumbnailUrl: ogImage,
              uploader: fallbackUsername != null ? '@$fallbackUsername' : null,
            ),
        ],
      );
    }

    final directMp4 = videoUrls.first;
    return MediaInfo(
      id: shortcode ?? originalUrl,
      url: directMp4,
      title: title,
      uploader: fallbackUsername != null ? '@$fallbackUsername' : null,
      thumbnailUrl: ogImage,
      videoFormats: [
        FormatOption(
          formatId: 'threads_hd',
          ext: 'mp4',
          resolution: 'HD',
          vcodec: 'avc1',
          acodec: 'mp4a',
          directUrl: directMp4,
        ),
      ],
    );
  }

  static MediaInfo? _extractFromEmbeddedJson(
    String html, {
    required String originalUrl,
    String? shortcode,
    String? fallbackUsername,
  }) {
    final scriptRegex = RegExp(
      r'<script[^>]*type="application/json"[^>]*>(.*?)</script>',
      dotAll: true,
      caseSensitive: false,
    );

    Map<String, dynamic>? matchedPost;
    Map<String, dynamic>? fallbackVideoPost;

    for (final match in scriptRegex.allMatches(html)) {
      final body = match.group(1);
      if (body == null || !body.contains('video_versions')) continue;
      try {
        final decoded = jsonDecode(body);
        _walkJson(decoded, (map) {
          final code = map['code']?.toString();
          final mediaContainer = _resolveMediaContainer(map);
          if (mediaContainer == null) return;
          if (shortcode != null && code == shortcode) {
            matchedPost ??= map;
          } else {
            fallbackVideoPost ??= map;
          }
        });
      } catch (_) {}
      if (matchedPost != null) break;
    }

    final post = matchedPost ?? fallbackVideoPost;
    if (post == null) return null;

    final mediaHost = _resolveMediaContainer(post) ?? post;
    final userMap = post['user'] ?? mediaHost['user'];
    final username = (userMap is Map ? userMap['username']?.toString() : null) ??
        fallbackUsername;
    final captionMap = post['caption'] ?? mediaHost['caption'];
    final captionText =
        captionMap is Map ? captionMap['text']?.toString() : null;
    final title = _cleanTitle(
      captionText,
      fallbackUsername: username,
      shortcode: shortcode ?? post['code']?.toString(),
    );
    final thumb = _extractThumbnail(mediaHost) ?? _extractThumbnail(post);

    // Check carousel_media for multi-video posts first.
    final carousel = mediaHost['carousel_media'];
    if (carousel is List && carousel.isNotEmpty) {
      final entries = <PlaylistEntry>[];
      for (var i = 0; i < carousel.length; i++) {
        final item = carousel[i];
        if (item is! Map<String, dynamic>) continue;
        final formats = _parseVideoVersions(item['video_versions']);
        if (formats.isEmpty) continue;
        entries.add(
          PlaylistEntry(
            id: '${post['code'] ?? 'threads'}_${i + 1}',
            url: formats.first.directUrl!,
            title: '$title (${i + 1})',
            thumbnailUrl: _extractThumbnail(item) ?? thumb,
            uploader: username != null ? '@$username' : null,
          ),
        );
      }
      if (entries.length > 1) {
        return MediaInfo(
          id: shortcode ?? post['code']?.toString() ?? originalUrl,
          url: originalUrl,
          title: title,
          uploader: username != null ? '@$username' : null,
          thumbnailUrl: thumb,
          isPlaylist: true,
          entries: entries,
        );
      } else if (entries.length == 1) {
        return MediaInfo(
          id: shortcode ?? post['code']?.toString() ?? originalUrl,
          url: entries.first.url,
          title: title,
          uploader: username != null ? '@$username' : null,
          thumbnailUrl: entries.first.thumbnailUrl ?? thumb,
          videoFormats: [
            FormatOption(
              formatId: 'threads_hd',
              ext: 'mp4',
              resolution: 'HD',
              vcodec: 'avc1',
              acodec: 'mp4a',
              directUrl: entries.first.url,
            ),
          ],
        );
      }
    }

    final formats = _parseVideoVersions(mediaHost['video_versions']);
    if (formats.isEmpty) return null;

    return MediaInfo(
      id: shortcode ?? post['code']?.toString() ?? originalUrl,
      url: formats.first.directUrl!,
      title: title,
      uploader: username != null ? '@$username' : null,
      thumbnailUrl: thumb,
      videoFormats: formats,
    );
  }

  /// Resolves the map containing `video_versions` or `carousel_media`,
  /// including nested `quoted_post`, `reposted_post`, or `linked_inline_media`.
  static Map<String, dynamic>? _resolveMediaContainer(
    Map<String, dynamic> map,
  ) {
    if (_hasVideoPayload(map)) return map;
    final textPostInfo = map['text_post_app_info'];
    if (textPostInfo is Map<String, dynamic>) {
      final shareInfo = textPostInfo['share_info'];
      if (shareInfo is Map<String, dynamic>) {
        for (final key in ['quoted_post', 'reposted_post']) {
          final nested = shareInfo[key];
          if (nested is Map<String, dynamic> && _hasVideoPayload(nested)) {
            return nested;
          }
        }
      }
      final inlineMedia = textPostInfo['linked_inline_media'];
      if (inlineMedia is Map<String, dynamic> && _hasVideoPayload(inlineMedia)) {
        return inlineMedia;
      }
    }
    return null;
  }

  static bool _hasVideoPayload(Map<String, dynamic> map) {
    final vv = map['video_versions'];
    if (vv is List && vv.isNotEmpty) return true;
    final carousel = map['carousel_media'];
    if (carousel is List) {
      for (final item in carousel) {
        if (item is Map &&
            item['video_versions'] is List &&
            (item['video_versions'] as List).isNotEmpty) {
          return true;
        }
      }
    }
    return false;
  }

  static List<FormatOption> _parseVideoVersions(dynamic rawVersions) {
    if (rawVersions is! List) return const [];
    final seenUrls = <String>{};
    final result = <FormatOption>[];

    for (var i = 0; i < rawVersions.length; i++) {
      final v = rawVersions[i];
      if (v is! Map) continue;
      final url = v['url']?.toString();
      if (url == null || url.isEmpty || !seenUrls.add(url)) continue;
      final width = (v['width'] as num?)?.toInt();
      final height = (v['height'] as num?)?.toInt();
      result.add(
        FormatOption(
          formatId: 'threads_${height ?? (i + 1)}',
          ext: 'mp4',
          height: height,
          resolution: (width != null && height != null)
              ? '${width}x$height'
              : (height != null ? '${height}p' : 'MP4'),
          vcodec: 'avc1',
          acodec: 'mp4a',
          directUrl: url,
        ),
      );
    }

    result.sort((a, b) => (b.height ?? 0).compareTo(a.height ?? 0));
    return result;
  }

  static String? _extractThumbnail(Map<String, dynamic> post) {
    final iv2 = post['image_versions2'];
    if (iv2 is Map && iv2['candidates'] is List) {
      final candidates = iv2['candidates'] as List;
      if (candidates.isNotEmpty && candidates.first is Map) {
        return (candidates.first as Map)['url']?.toString();
      }
    }
    return null;
  }

  static void _walkJson(
    dynamic node,
    void Function(Map<String, dynamic>) visit,
  ) {
    if (node is Map<String, dynamic>) {
      visit(node);
      for (final value in node.values) {
        _walkJson(value, visit);
      }
    } else if (node is List) {
      for (final item in node) {
        _walkJson(item, visit);
      }
    }
  }

  static List<String> _extractVideoTagUrls(String html) {
    final regex = RegExp(
      r'<(?:video|source)[^>]+src=["\x27](https?://[^"\x27]+)["\x27]',
      caseSensitive: false,
    );
    final seen = <String>{};
    final urls = <String>[];
    for (final m in regex.allMatches(html)) {
      final raw = m.group(1);
      if (raw == null) continue;
      final unescaped = _unescapeHtml(raw);
      if (seen.add(unescaped)) {
        urls.add(unescaped);
      }
    }
    return urls;
  }

  static List<String> _extractEscapedMp4Urls(String html) {
    final regex = RegExp(
      r'"url"\s*:\s*"(https?:\\?/\\?/[^"]*?(?:cdninstagram\.com|fbcdn\.net)[^"]*?\.mp4[^"]*)"',
      caseSensitive: false,
    );
    final seen = <String>{};
    final urls = <String>[];
    for (final m in regex.allMatches(html)) {
      final raw = m.group(1);
      if (raw == null) continue;
      final unescaped = _unescapeHtml(
        raw
            .replaceAll(r'\/', '/')
            .replaceAll(r'\u0026', '&')
            .replaceAll(r'\u003d', '='),
      );
      if (seen.add(unescaped)) {
        urls.add(unescaped);
      }
    }
    return urls;
  }

  static String? _extractMetaContent(String html, String property) {
    final escaped = RegExp.escape(property);
    final regex1 = RegExp(
      '<meta[^>]+property=["\x27]$escaped["\x27][^>]+content=["\x27]([^"\x27]+)["\x27]',
      caseSensitive: false,
    );
    final regex2 = RegExp(
      '<meta[^>]+content=["\x27]([^"\x27]+)["\x27][^>]+property=["\x27]$escaped["\x27]',
      caseSensitive: false,
    );
    final raw = regex1.firstMatch(html)?.group(1) ??
        regex2.firstMatch(html)?.group(1);
    return raw != null ? _unescapeHtml(raw) : null;
  }

  static String _unescapeHtml(String input) => input
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#x27;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');

  static String _cleanTitle(
    String? raw, {
    String? fallbackUsername,
    String? shortcode,
  }) {
    final cleaned = raw?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
    if (cleaned.isNotEmpty) {
      return cleaned.length > 90 ? '${cleaned.substring(0, 89)}…' : cleaned;
    }
    if (fallbackUsername != null && shortcode != null) {
      return '@$fallbackUsername - $shortcode';
    }
    return shortcode ?? 'Threads Video';
  }

  static const Map<String, String> _defaultHeaders = {
    'User-Agent':
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    'Accept':
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
    'Accept-Language': 'zh-TW,zh;q=0.9,en-US;q=0.8,en;q=0.7',
    'Sec-Fetch-Site': 'none',
    'Sec-Fetch-Mode': 'navigate',
    'Sec-Fetch-User': '?1',
    'Sec-Fetch-Dest': 'document',
    'Upgrade-Insecure-Requests': '1',
  };
}

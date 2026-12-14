import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';

/// Pure-Dart extractor for public Threads (`threads.com` / `threads.net`) posts.
///
/// `yt-dlp` does not currently ship a built-in Threads extractor and falls back
/// to its generic extractor, which often fails on Threads post URLs.
/// This extractor queries the official public `/embed` page (and canonical post
/// page as fallback) and parses `<video>` / embedded JSON `video_versions` /
/// OpenGraph tags to resolve direct progressive MP4 CDN streams.
class ThreadsExtractor {
  ThreadsExtractor({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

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

  /// Fetches and parses a public Threads post into a standard [MediaInfo].
  Future<MediaInfo> extract(String rawUrl) async {
    var parsed = parseUrl(rawUrl);

    // Follow short /share/ links to get the canonical post path.
    if (parsed.shortcode == null) {
      try {
        final headRes = await _dio.get<String>(
          parsed.cleanUrl,
          options: Options(
            headers: _defaultHeaders,
            followRedirects: true,
            validateStatus: (s) => s != null && s < 500,
          ),
        );
        final finalUrl = headRes.realUri.toString();
        if (finalUrl.isNotEmpty) {
          parsed = parseUrl(finalUrl);
        }
      } catch (_) {}
    }

    final candidateUrls = <String>[
      if (parsed.username != null && parsed.shortcode != null)
        'https://www.threads.com/@${parsed.username}/post/${parsed.shortcode}/embed'
      else if (parsed.shortcode != null)
        'https://www.threads.com/t/${parsed.shortcode}/embed',
      parsed.cleanUrl,
      if (parsed.cleanUrl.contains('threads.com'))
        parsed.cleanUrl.replaceFirst('threads.com', 'threads.net'),
    ];

    for (final target in candidateUrls) {
      try {
        final res = await _dio.get<String>(
          target,
          options: Options(
            headers: _defaultHeaders,
            followRedirects: true,
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 10),
            validateStatus: (s) => s != null && s < 500,
          ),
        );
        final html = res.data ?? '';
        if (html.isEmpty) continue;

        final info = parseHtml(
          html,
          originalUrl: parsed.cleanUrl,
          shortcode: parsed.shortcode,
          fallbackUsername: parsed.username,
        );
        if (info != null) return info;
      } catch (_) {
        // Try next candidate endpoint.
      }
    }

    throw const EngineException(
      AppErrorCode.unavailable,
      'Could not extract public video from Threads post (post may be private, image-only, or login-gated).',
    );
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
          final hasVideos = _hasVideoPayload(map);
          if (!hasVideos) return;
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

    final userMap = post['user'];
    final username = (userMap is Map ? userMap['username']?.toString() : null) ??
        fallbackUsername;
    final captionMap = post['caption'];
    final captionText =
        captionMap is Map ? captionMap['text']?.toString() : null;
    final title = _cleanTitle(
      captionText,
      fallbackUsername: username,
      shortcode: shortcode ?? post['code']?.toString(),
    );
    final thumb = _extractThumbnail(post);

    // Check carousel_media for multi-video posts first.
    final carousel = post['carousel_media'];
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

    final formats = _parseVideoVersions(post['video_versions']);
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
        'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
    'Accept-Language': 'zh-TW,zh;q=0.9,en-US;q=0.8,en;q=0.7',
    'Sec-Fetch-Mode': 'navigate',
    'Sec-Fetch-Dest': 'document',
  };
}

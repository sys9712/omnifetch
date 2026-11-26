import 'dart:convert';

/// Supported download modes.
enum DownloadMode { video, audio }

/// Supported video merge container formats.
enum VideoContainer { mp4, mkv, webm }

/// Supported audio extraction formats.
enum AudioFormat { mp3, m4a, flac, opus }

/// A single available stream format returned by yt-dlp.
class FormatOption {
  const FormatOption({
    required this.formatId,
    required this.ext,
    this.resolution,
    this.height,
    this.fps,
    this.filesizeApprox,
    this.vcodec,
    this.acodec,
    this.abr,
  });

  final String formatId;
  final String ext;
  final String? resolution;
  final int? height;
  final double? fps;
  final int? filesizeApprox;
  final String? vcodec;
  final String? acodec;
  final double? abr;

  bool get hasVideo => vcodec != null && vcodec != 'none';
  bool get hasAudio => acodec != null && acodec != 'none';
  bool get isAudioOnly => !hasVideo && hasAudio;

  String get displayLabel {
    if (isAudioOnly) {
      final bitrate = abr != null ? '${abr!.round()} kbps' : '';
      return '${ext.toUpperCase()} ${bitrate.isNotEmpty ? '($bitrate)' : ''}'.trim();
    }
    final res = height != null ? '${height}p' : (resolution ?? formatId);
    final fpsText = (fps != null && fps! > 30) ? '${fps!.round()}fps' : '';
    final sizeText = filesizeApprox != null ? ' · ${_formatBytes(filesizeApprox!)}' : '';
    return '$res${fpsText.isNotEmpty ? ' $fpsText' : ''} · ${ext.toUpperCase()}$sizeText';
  }

  factory FormatOption.fromJson(Map<String, dynamic> json) {
    final size = json['filesize'] ?? json['filesize_approx'];
    return FormatOption(
      formatId: json['format_id']?.toString() ?? '',
      ext: json['ext']?.toString() ?? 'mp4',
      resolution: json['resolution']?.toString(),
      height: (json['height'] as num?)?.toInt(),
      fps: (json['fps'] as num?)?.toDouble(),
      filesizeApprox: (size as num?)?.toInt(),
      vcodec: json['vcodec']?.toString(),
      acodec: json['acodec']?.toString(),
      abr: (json['abr'] as num?)?.toDouble(),
    );
  }
}

/// An entry inside a playlist or channel.
class PlaylistEntry {
  const PlaylistEntry({
    required this.id,
    required this.url,
    required this.title,
    this.durationSeconds,
    this.thumbnailUrl,
    this.uploader,
  });

  final String id;
  final String url;
  final String title;
  final int? durationSeconds;
  final String? thumbnailUrl;
  final String? uploader;

  factory PlaylistEntry.fromJson(Map<String, dynamic> json) {
    final rawUrl = json['webpage_url']?.toString() ??
        json['url']?.toString() ??
        '';
    final id = json['id']?.toString() ?? rawUrl;
    String resolvedUrl = rawUrl;
    if (resolvedUrl.isNotEmpty && !resolvedUrl.startsWith('http')) {
      // yt-dlp flat-playlist for YouTube sometimes returns bare video IDs.
      resolvedUrl = 'https://www.youtube.com/watch?v=$resolvedUrl';
    }
    String? thumb = json['thumbnail']?.toString();
    if (thumb == null && json['thumbnails'] is List && (json['thumbnails'] as List).isNotEmpty) {
      final last = (json['thumbnails'] as List).last;
      if (last is Map && last['url'] != null) {
        thumb = last['url'].toString();
      }
    }
    return PlaylistEntry(
      id: id,
      url: resolvedUrl,
      title: json['title']?.toString() ?? id,
      durationSeconds: (json['duration'] as num?)?.toInt(),
      thumbnailUrl: thumb,
      uploader: json['uploader']?.toString() ?? json['channel']?.toString(),
    );
  }
}

/// Parsed metadata for a single video/audio item or a playlist/channel.
class MediaInfo {
  const MediaInfo({
    required this.id,
    required this.url,
    required this.title,
    this.uploader,
    this.durationSeconds,
    this.thumbnailUrl,
    this.isPlaylist = false,
    this.entries = const [],
    this.videoFormats = const [],
    this.audioFormats = const [],
  });

  final String id;
  final String url;
  final String title;
  final String? uploader;
  final int? durationSeconds;
  final String? thumbnailUrl;
  final bool isPlaylist;
  final List<PlaylistEntry> entries;
  final List<FormatOption> videoFormats;
  final List<FormatOption> audioFormats;

  factory MediaInfo.fromYtDlpJson(String rawJson, String fallbackUrl) {
    final map = jsonDecode(rawJson) as Map<String, dynamic>;
    final type = map['_type']?.toString();
    final rawEntries = map['entries'];
    final isPlaylist = type == 'playlist' || (rawEntries is List && rawEntries.isNotEmpty);

    final entries = <PlaylistEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map<String, dynamic>) {
          final entry = PlaylistEntry.fromJson(item);
          if (entry.url.isNotEmpty) {
            entries.add(entry);
          }
        }
      }
    }

    final rawFormats = map['formats'];
    final videoByHeight = <int, FormatOption>{};
    final audioFormats = <FormatOption>[];

    if (rawFormats is List) {
      for (final f in rawFormats) {
        if (f is! Map<String, dynamic>) continue;
        final opt = FormatOption.fromJson(f);
        if (opt.formatId.isEmpty) continue;
        if (opt.hasVideo && opt.height != null) {
          final existing = videoByHeight[opt.height!];
          // Prefer higher fps or mp4/avc/larger stream per height tier.
          if (existing == null ||
              (opt.fps ?? 0) > (existing.fps ?? 0) ||
              (opt.ext == 'mp4' && existing.ext != 'mp4')) {
            videoByHeight[opt.height!] = opt;
          }
        } else if (opt.isAudioOnly) {
          audioFormats.add(opt);
        }
      }
    }

    final sortedVideo = videoByHeight.values.toList()
      ..sort((a, b) => (b.height ?? 0).compareTo(a.height ?? 0));
    audioFormats.sort((a, b) => (b.abr ?? 0).compareTo(a.abr ?? 0));

    return MediaInfo(
      id: map['id']?.toString() ?? fallbackUrl,
      url: map['webpage_url']?.toString() ?? fallbackUrl,
      title: map['title']?.toString() ?? fallbackUrl,
      uploader: map['uploader']?.toString() ?? map['channel']?.toString(),
      durationSeconds: (map['duration'] as num?)?.toInt(),
      thumbnailUrl: map['thumbnail']?.toString(),
      isPlaylist: isPlaylist,
      entries: entries,
      videoFormats: sortedVideo,
      audioFormats: audioFormats,
    );
  }
}

/// Parameters for launching a single download job.
class DownloadRequest {
  const DownloadRequest({
    required this.url,
    required this.title,
    required this.mode,
    required this.outputDir,
    this.thumbnailUrl,
    this.formatId,
    this.videoContainer = VideoContainer.mp4,
    this.audioFormat = AudioFormat.mp3,
    this.embedThumbnail = true,
    this.embedMetadata = true,
    this.cookiesFile,
    this.proxyUrl,
  });

  final String url;
  final String title;
  final String? thumbnailUrl;
  final DownloadMode mode;
  final String outputDir;
  final String? formatId;
  final VideoContainer videoContainer;
  final AudioFormat audioFormat;
  final bool embedThumbnail;
  final bool embedMetadata;

  /// Reserved for v2 cookie/proxy support without refactoring the engine API.
  final String? cookiesFile;
  final String? proxyUrl;

  String get formatLabel {
    if (mode == DownloadMode.audio) {
      return audioFormat.name.toUpperCase();
    }
    return videoContainer.name.toUpperCase();
  }
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

String formatDuration(int? seconds) {
  if (seconds == null || seconds <= 0) return '--:--';
  final duration = Duration(seconds: seconds);
  final hours = duration.inHours;
  final mins = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$mins:$secs';
  }
  return '$mins:$secs';
}

String formatFileSize(int? bytes) {
  if (bytes == null || bytes <= 0) return '';
  return _formatBytes(bytes);
}

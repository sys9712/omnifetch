import 'dart:convert';

/// Supported download modes.
enum DownloadMode { video, audio }

/// Supported video merge container formats.
enum VideoContainer { mp4, mkv, webm }

/// Supported audio extraction formats.
enum AudioFormat { mp3, m4a, flac, opus }

/// Pure audio download strategy: direct original stream vs FFmpeg transcode.
enum AudioDownloadStrategy { originalStream, transcode }

/// Output filename naming presets.
enum FilenameTemplate {
  title,
  uploaderTitle,
  titleResolution,
  titleId,
}

/// Standard audio transcode bitrates in kbps.
const List<int> kAudioBitrateOptions = [320, 256, 192, 128, 96, 64];

/// Estimates transcoded audio file size in bytes from duration & bitrate.
int? estimateAudioBytes({
  required int? durationSeconds,
  required AudioFormat format,
  required int bitrateKbps,
}) {
  if (durationSeconds == null || durationSeconds <= 0) return null;
  if (format == AudioFormat.flac) {
    // FLAC lossless typically averages ~850 kbps for 16-bit 44.1/48kHz stereo.
    return (durationSeconds * 850 * 1000 / 8).round();
  }
  return (durationSeconds * bitrateKbps * 1000 / 8).round();
}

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
    this.vbr,
    this.tbr,
    this.asr,
    this.formatNote,
    this.directUrl,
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
  final double? vbr;
  final double? tbr;
  final int? asr;
  final String? formatNote;
  final String? directUrl;

  bool get hasVideo => vcodec != null && vcodec != 'none';
  bool get hasAudio => acodec != null && acodec != 'none';
  bool get isAudioOnly => !hasVideo && hasAudio;

  /// Normalized human-readable primary codec label (H.264 / VP9 / AV1 / Opus / AAC).
  String get codecLabel {
    final raw = (isAudioOnly ? acodec : vcodec)?.toLowerCase() ?? '';
    if (raw.startsWith('avc') || raw.contains('h264')) return 'H.264';
    if (raw.startsWith('av01') || raw.contains('av1')) return 'AV1';
    if (raw.startsWith('vp09') || raw.startsWith('vp9')) return 'VP9';
    if (raw.startsWith('vp8')) return 'VP8';
    if (raw.startsWith('hev') || raw.startsWith('hvc') || raw.contains('265')) {
      return 'HEVC';
    }
    if (raw.contains('opus')) return 'Opus';
    if (raw.startsWith('mp4a') || raw.contains('aac')) return 'AAC';
    if (raw.contains('vorbis')) return 'Vorbis';
    if (raw.contains('mp3')) return 'MP3';
    if (raw.contains('flac')) return 'FLAC';
    if (raw.isEmpty || raw == 'none') return ext.toUpperCase();
    return raw.split('.').first.toUpperCase();
  }

  bool get isH264Compatible => codecLabel == 'H.264';

  /// Effective bitrate in kbps for display & size estimation.
  double? get effectiveBitrateKbps {
    if (isAudioOnly) return abr ?? tbr;
    return vbr ?? tbr;
  }

  String get bitrateLabel {
    final kbps = effectiveBitrateKbps;
    if (kbps == null || kbps <= 0) return '—';
    if (kbps >= 1000) {
      return '${(kbps / 1000).toStringAsFixed(1)} Mbps';
    }
    return '${kbps.round()} kbps';
  }

  String get qualityLabel {
    if (isAudioOnly) {
      final rate = asr != null ? ' · ${(asr! / 1000).toStringAsFixed(0)}kHz' : '';
      return '${ext.toUpperCase()}$rate';
    }
    final res = height != null ? '${height}p' : (resolution ?? formatId);
    final fpsText = (fps != null && fps! > 30) ? '${fps!.round()}fps' : '';
    return fpsText.isNotEmpty ? '$res $fpsText' : res;
  }

  /// Returns exact/approx filesize or estimates from bitrate & duration.
  int? estimatedBytes(int? durationSeconds) {
    if (filesizeApprox != null && filesizeApprox! > 0) return filesizeApprox;
    final kbps = effectiveBitrateKbps;
    if (kbps != null && kbps > 0 && durationSeconds != null && durationSeconds > 0) {
      return (durationSeconds * kbps * 1000 / 8).round();
    }
    return null;
  }

  String get displayLabel {
    if (isAudioOnly) {
      final bitrate = abr != null ? '${abr!.round()} kbps' : '';
      return '${ext.toUpperCase()} · $codecLabel ${bitrate.isNotEmpty ? '($bitrate)' : ''}'.trim();
    }
    final sizeText = filesizeApprox != null ? ' · ${_formatBytes(filesizeApprox!)}' : '';
    return '$qualityLabel · $codecLabel · ${ext.toUpperCase()}$sizeText';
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
      vbr: (json['vbr'] as num?)?.toDouble(),
      tbr: (json['tbr'] as num?)?.toDouble(),
      asr: (json['asr'] as num?)?.toInt(),
      formatNote: json['format_note']?.toString(),
    );
  }
}

/// Available subtitle language option parsed from yt-dlp metadata.
class SubtitleOption {
  const SubtitleOption({
    required this.langCode,
    required this.name,
    this.isAutoGenerated = false,
  });

  final String langCode;
  final String name;
  final bool isAutoGenerated;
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
    final rawUrl = json['webpage_url']?.toString() ?? json['url']?.toString() ?? '';
    final id = json['id']?.toString() ?? rawUrl;
    String resolvedUrl = rawUrl;
    if (resolvedUrl.isNotEmpty && !resolvedUrl.startsWith('http')) {
      resolvedUrl = 'https://www.youtube.com/watch?v=$resolvedUrl';
    }
    String? thumb = json['thumbnail']?.toString();
    if (thumb == null &&
        json['thumbnails'] is List &&
        (json['thumbnails'] as List).isNotEmpty) {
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
    this.subtitles = const [],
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
  final List<SubtitleOption> subtitles;

  /// Best available audio stream size (for estimating video + audio merged total).
  int? get bestAudioEstimatedBytes {
    if (audioFormats.isEmpty) return null;
    return audioFormats.first.estimatedBytes(durationSeconds);
  }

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
    // Keep distinct (height, codecLabel) combinations so Pro users can choose
    // between H.264, VP9, and AV1 at the same resolution.
    final videoByTier = <String, FormatOption>{};
    final audioFormats = <FormatOption>[];

    if (rawFormats is List) {
      for (final f in rawFormats) {
        if (f is! Map<String, dynamic>) continue;
        final opt = FormatOption.fromJson(f);
        if (opt.formatId.isEmpty) continue;
        if (opt.hasVideo && opt.height != null) {
          final tierKey = '${opt.height}_${opt.codecLabel}_${(opt.fps ?? 30) > 30 ? 'hi' : 'std'}';
          final existing = videoByTier[tierKey];
          if (existing == null ||
              (opt.effectiveBitrateKbps ?? 0) > (existing.effectiveBitrateKbps ?? 0)) {
            videoByTier[tierKey] = opt;
          }
        } else if (opt.isAudioOnly) {
          audioFormats.add(opt);
        }
      }
    }

    final sortedVideo = videoByTier.values.toList()
      ..sort((a, b) {
        final hCmp = (b.height ?? 0).compareTo(a.height ?? 0);
        if (hCmp != 0) return hCmp;
        final fpsCmp = (b.fps ?? 0).compareTo(a.fps ?? 0);
        if (fpsCmp != 0) return fpsCmp;
        return (b.effectiveBitrateKbps ?? 0).compareTo(a.effectiveBitrateKbps ?? 0);
      });

    audioFormats.sort(
      (a, b) => (b.effectiveBitrateKbps ?? 0).compareTo(a.effectiveBitrateKbps ?? 0),
    );

    // Parse manual subtitles first, then common automatic captions.
    final subtitles = <SubtitleOption>[];
    final seenLangs = <String>{};

    void parseSubMap(dynamic rawMap, {required bool isAuto}) {
      if (rawMap is! Map) return;
      for (final entry in rawMap.entries) {
        final code = entry.key.toString();
        if (code == 'live_chat' || seenLangs.contains(code)) continue;
        // For auto captions, keep major languages to avoid 150+ clutter items.
        if (isAuto && !_isCommonAutoSubLang(code)) continue;
        String displayName = code;
        if (entry.value is List && (entry.value as List).isNotEmpty) {
          final first = (entry.value as List).first;
          if (first is Map && first['name'] != null) {
            displayName = first['name'].toString();
          }
        }
        seenLangs.add(code);
        subtitles.add(
          SubtitleOption(
            langCode: code,
            name: displayName,
            isAutoGenerated: isAuto,
          ),
        );
      }
    }

    parseSubMap(map['subtitles'], isAuto: false);
    parseSubMap(map['automatic_captions'], isAuto: true);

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
      subtitles: subtitles,
    );
  }

  static bool _isCommonAutoSubLang(String code) {
    final lower = code.toLowerCase();
    return lower == 'zh-hant' ||
        lower == 'zh-tw' ||
        lower == 'zh-hans' ||
        lower == 'zh-cn' ||
        lower == 'en' ||
        lower == 'ja' ||
        lower == 'ko';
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
    this.audioFormatId,
    this.audioStrategy = AudioDownloadStrategy.transcode,
    this.audioBitrateKbps = 192,
    this.videoContainer = VideoContainer.mp4,
    this.audioFormat = AudioFormat.mp3,
    this.embedThumbnail = true,
    this.embedMetadata = true,
    this.subtitleLangs = const [],
    this.embedSubtitles = false,
    this.clipStart,
    this.clipEnd,
    this.filenameTemplate = FilenameTemplate.title,
    this.cookiesFile,
    this.proxyUrl,
  });

  final String url;
  final String title;
  final String? thumbnailUrl;
  final DownloadMode mode;
  final String outputDir;
  final String? formatId;
  final String? audioFormatId;
  final AudioDownloadStrategy audioStrategy;
  final int audioBitrateKbps;
  final VideoContainer videoContainer;
  final AudioFormat audioFormat;
  final bool embedThumbnail;
  final bool embedMetadata;
  final List<String> subtitleLangs;
  final bool embedSubtitles;
  final String? clipStart;
  final String? clipEnd;
  final FilenameTemplate filenameTemplate;
  final String? cookiesFile;
  final String? proxyUrl;

  bool get hasClipRange =>
      (clipStart != null && clipStart!.trim().isNotEmpty) ||
      (clipEnd != null && clipEnd!.trim().isNotEmpty);

  String? get clipRangeLabel {
    if (!hasClipRange) return null;
    final start = (clipStart?.trim().isNotEmpty ?? false) ? clipStart!.trim() : '0:00';
    final end = (clipEnd?.trim().isNotEmpty ?? false) ? clipEnd!.trim() : 'end';
    return '$start–$end';
  }

  String get formatLabel {
    if (mode == DownloadMode.audio) {
      if (audioStrategy == AudioDownloadStrategy.originalStream &&
          audioFormatId != null &&
          audioFormatId!.isNotEmpty) {
        return 'RAW #$audioFormatId';
      }
      if (audioFormat == AudioFormat.flac) {
        return 'FLAC';
      }
      return '${audioFormat.name.toUpperCase()} ${audioBitrateKbps}k';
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

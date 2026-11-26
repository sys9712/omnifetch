import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:path/path.dart' as p;

/// Builds consistent yt-dlp CLI arguments and parses structured progress lines
/// for both Desktop and Android engines.
class YtDlpArgsBuilder {
  const YtDlpArgsBuilder._();

  static const String progressPrefix = 'OMNI_PROG|';
  static const String finalPathPrefix = 'OMNI_FILE|';

  static const String progressTemplate =
      'download:$progressPrefix%(progress.status)s|%(progress.downloaded_bytes)s|%(progress.total_bytes)s|%(progress.total_bytes_estimate)s|%(progress._speed_str)s|%(progress._eta_str)s';

  /// Arguments for inspecting single videos or playlists without downloading.
  static List<String> buildMetadataArgs(
    String url, {
    String? cookiesFile,
    String? proxyUrl,
  }) {
    final args = <String>[
      '--dump-single-json',
      '--flat-playlist',
      '--no-warnings',
      '--no-check-certificates',
    ];
    if (cookiesFile != null && cookiesFile.isNotEmpty) {
      args.addAll(['--cookies', cookiesFile]);
    }
    if (proxyUrl != null && proxyUrl.isNotEmpty) {
      args.addAll(['--proxy', proxyUrl]);
    }
    args.add(url);
    return args;
  }

  /// Arguments for downloading a single video or extracting audio.
  static List<String> buildDownloadArgs(
    DownloadRequest request, {
    String? ffmpegLocation,
  }) {
    final outputTemplate = p.join(request.outputDir, '%(title).120B [%(id)s].%(ext)s');
    final args = <String>[
      '--newline',
      '--no-playlist',
      '--continue',
      '--part',
      '--no-warnings',
      '--progress-template',
      progressTemplate,
      '--print',
      'after_move:$finalPathPrefix%(filepath)s',
      '-o',
      outputTemplate,
    ];

    if (ffmpegLocation != null && ffmpegLocation.isNotEmpty) {
      args.addAll(['--ffmpeg-location', ffmpegLocation]);
    }

    if (request.mode == DownloadMode.audio) {
      args.addAll([
        '-x',
        '--audio-format',
        request.audioFormat.name,
        '--audio-quality',
        '0',
      ]);
      if (request.embedThumbnail) {
        args.add('--embed-thumbnail');
      }
      if (request.embedMetadata) {
        args.add('--add-metadata');
      }
    } else {
      final formatSelector = (request.formatId != null && request.formatId!.isNotEmpty)
          ? '${request.formatId}+bestaudio/best'
          : 'bestvideo+bestaudio/best';
      args.addAll([
        '-f',
        formatSelector,
        '--merge-output-format',
        request.videoContainer.name,
      ]);
      if (request.embedMetadata) {
        args.add('--add-metadata');
      }
    }

    if (request.cookiesFile != null && request.cookiesFile!.isNotEmpty) {
      args.addAll(['--cookies', request.cookiesFile!]);
    }
    if (request.proxyUrl != null && request.proxyUrl!.isNotEmpty) {
      args.addAll(['--proxy', request.proxyUrl!]);
    }

    args.add(request.url);
    return args;
  }

  /// Parses a stdout line into a [DownloadProgressEvent] if it matches our template.
  static DownloadProgressEvent? parseOutputLine(String taskId, String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith(finalPathPrefix)) {
      final path = trimmed.substring(finalPathPrefix.length).trim();
      if (path.isNotEmpty) {
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.completed,
          progress: 1.0,
          outputPath: path,
        );
      }
      return null;
    }

    if (trimmed.startsWith(progressPrefix)) {
      final parts = trimmed.substring(progressPrefix.length).split('|');
      if (parts.length < 6) return null;

      final status = parts[0].trim();
      final downloaded = int.tryParse(parts[1].trim());
      final total = int.tryParse(parts[2].trim()) ?? int.tryParse(parts[3].trim());
      final speed = _cleanMetric(parts[4]);
      final eta = _cleanMetric(parts[5]);

      if (status == 'finished') {
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.postProcessing,
          progress: 0.99,
          downloadedBytes: downloaded,
          totalBytes: total,
        );
      }

      double progress = 0.0;
      if (downloaded != null && total != null && total > 0) {
        progress = (downloaded / total).clamp(0.0, 0.99);
      }

      return DownloadProgressEvent(
        taskId: taskId,
        type: DownloadEventType.progress,
        progress: progress,
        downloadedBytes: downloaded,
        totalBytes: total,
        speedText: speed,
        etaText: eta,
      );
    }

    if (trimmed.startsWith('[Merger]') ||
        trimmed.startsWith('[ExtractAudio]') ||
        trimmed.startsWith('[EmbedThumbnail]') ||
        trimmed.startsWith('[Metadata]')) {
      return DownloadProgressEvent(
        taskId: taskId,
        type: DownloadEventType.postProcessing,
        progress: 0.99,
      );
    }

    return null;
  }

  static String? _cleanMetric(String raw) {
    final value = raw.trim();
    if (value.isEmpty || value == 'NA' || value == 'Unknown') return null;
    return value;
  }
}

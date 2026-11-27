import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';

/// Event emitted during a download job.
enum DownloadEventType {
  fetching,
  progress,
  postProcessing,
  log,
  completed,
  failed,
  canceled,
}

/// Real-time progress, log, or lifecycle update from the underlying engine.
class DownloadProgressEvent {
  const DownloadProgressEvent({
    required this.taskId,
    required this.type,
    this.progress = 0.0,
    this.downloadedBytes,
    this.totalBytes,
    this.speedText,
    this.etaText,
    this.outputPath,
    this.rawLogLine,
    this.errorCode,
    this.errorDetail,
  });

  final String taskId;
  final DownloadEventType type;
  final double progress;
  final int? downloadedBytes;
  final int? totalBytes;
  final String? speedText;
  final String? etaText;
  final String? outputPath;
  final String? rawLogLine;
  final AppErrorCode? errorCode;
  final String? errorDetail;
}

/// Result of checking or applying an engine update.
class EngineUpdateResult {
  const EngineUpdateResult({
    required this.updated,
    required this.version,
    this.message,
  });

  final bool updated;
  final String version;
  final String? message;
}

/// Exception thrown by [DownloaderEngine] with a classified [AppErrorCode].
class EngineException implements Exception {
  const EngineException(this.code, this.rawMessage);

  final AppErrorCode code;
  final String rawMessage;

  @override
  String toString() => 'EngineException($code): $rawMessage';
}

/// Unified platform-agnostic interface for Desktop (yt-dlp CLI) and Android (youtubedl-android).
abstract class DownloaderEngine {
  Future<void> initialize();

  Future<MediaInfo> fetchMetadata(
    String url, {
    String? cookiesFile,
    String? proxyUrl,
  });

  Stream<DownloadProgressEvent> startDownload(
    String taskId,
    DownloadRequest request,
  );

  Future<void> cancelDownload(String taskId);

  Future<String> getEngineVersion();

  Future<EngineUpdateResult> updateEngine();
}

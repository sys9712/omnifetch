import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';

/// Lifecycle states for a download task in the queue/history.
enum DownloadTaskStatus {
  queued,
  fetching,
  downloading,
  postProcessing,
  paused,
  completed,
  failed,
  canceled,
}

/// Immutable snapshot of a download task.
class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.url,
    required this.title,
    required this.mode,
    required this.formatLabel,
    required this.outputDir,
    required this.status,
    required this.createdAt,
    this.thumbnailUrl,
    this.formatId,
    this.videoContainer = VideoContainer.mp4,
    this.audioFormat = AudioFormat.mp3,
    this.embedThumbnail = true,
    this.embedMetadata = true,
    this.outputPath,
    this.progress = 0.0,
    this.speedText,
    this.etaText,
    this.downloadedBytes,
    this.totalBytes,
    this.errorCode,
    this.errorDetail,
    this.completedAt,
  });

  final String id;
  final String url;
  final String title;
  final String? thumbnailUrl;
  final DownloadMode mode;
  final String formatLabel;
  final String? formatId;
  final VideoContainer videoContainer;
  final AudioFormat audioFormat;
  final bool embedThumbnail;
  final bool embedMetadata;
  final String outputDir;
  final String? outputPath;
  final DownloadTaskStatus status;
  final double progress;
  final String? speedText;
  final String? etaText;
  final int? downloadedBytes;
  final int? totalBytes;
  final AppErrorCode? errorCode;
  final String? errorDetail;
  final DateTime createdAt;
  final DateTime? completedAt;

  bool get isActive =>
      status == DownloadTaskStatus.queued ||
      status == DownloadTaskStatus.fetching ||
      status == DownloadTaskStatus.downloading ||
      status == DownloadTaskStatus.postProcessing;

  bool get isRunning =>
      status == DownloadTaskStatus.fetching ||
      status == DownloadTaskStatus.downloading ||
      status == DownloadTaskStatus.postProcessing;

  bool get isFinished =>
      status == DownloadTaskStatus.completed ||
      status == DownloadTaskStatus.failed ||
      status == DownloadTaskStatus.canceled;

  DownloadRequest toRequest() => DownloadRequest(
        url: url,
        title: title,
        thumbnailUrl: thumbnailUrl,
        mode: mode,
        outputDir: outputDir,
        formatId: formatId,
        videoContainer: videoContainer,
        audioFormat: audioFormat,
        embedThumbnail: embedThumbnail,
        embedMetadata: embedMetadata,
      );

  DownloadTask copyWith({
    String? title,
    String? thumbnailUrl,
    String? outputPath,
    DownloadTaskStatus? status,
    double? progress,
    String? speedText,
    String? etaText,
    int? downloadedBytes,
    int? totalBytes,
    AppErrorCode? errorCode,
    String? errorDetail,
    DateTime? completedAt,
    bool clearError = false,
  }) {
    return DownloadTask(
      id: id,
      url: url,
      title: title ?? this.title,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      mode: mode,
      formatLabel: formatLabel,
      formatId: formatId,
      videoContainer: videoContainer,
      audioFormat: audioFormat,
      embedThumbnail: embedThumbnail,
      embedMetadata: embedMetadata,
      outputDir: outputDir,
      outputPath: outputPath ?? this.outputPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      speedText: speedText ?? this.speedText,
      etaText: etaText ?? this.etaText,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      errorDetail: clearError ? null : (errorDetail ?? this.errorDetail),
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

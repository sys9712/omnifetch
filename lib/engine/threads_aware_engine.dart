import 'dart:async';

import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/threads_extractor.dart';
import 'package:omnifetch/state/debug_log_service.dart';

/// Decorator around [DownloaderEngine] that intercepts `threads.com` /
/// `threads.net` URLs via [ThreadsExtractor] on both Desktop and Android,
/// falling back to the underlying `yt-dlp` engine if needed.
class ThreadsAwareEngine implements DownloaderEngine {
  ThreadsAwareEngine(
    this._inner, {
    ThreadsExtractor? threadsExtractor,
  }) : _threadsExtractor = threadsExtractor ?? ThreadsExtractor();

  final DownloaderEngine _inner;
  final ThreadsExtractor _threadsExtractor;

  @override
  Future<void> initialize() => _inner.initialize();

  @override
  Future<MediaInfo> fetchMetadata(
    String url, {
    String? cookiesFile,
    String? proxyUrl,
  }) async {
    final logger = DebugLogService.instance;
    EngineException? threadsError;
    if (ThreadsExtractor.isThreadsUrl(url)) {
      try {
        return await _threadsExtractor.extract(
          url,
          cookiesFile: cookiesFile,
          proxyUrl: proxyUrl,
        );
      } on EngineException catch (e) {
        if (e.code == AppErrorCode.rateLimited) {
          rethrow;
        }
        threadsError = e;
        logger.logDiagnostic(
          'ENGINE',
          'ThreadsExtractor failed (${e.code.name}): ${e.rawMessage}; trying yt-dlp fallback...',
        );
      } catch (e) {
        logger.logDiagnostic(
          'ENGINE',
          'ThreadsExtractor unexpected error: $e; trying yt-dlp fallback...',
        );
      }
    }

    try {
      return await _inner.fetchMetadata(
        url,
        cookiesFile: cookiesFile,
        proxyUrl: proxyUrl,
      );
    } catch (e) {
      logger.logDiagnostic('ENGINE', 'yt-dlp fetchMetadata failed: $e');
      if (threadsError != null) {
        throw threadsError;
      }
      rethrow;
    }
  }

  @override
  Stream<DownloadProgressEvent> startDownload(
    String taskId,
    DownloadRequest request,
  ) {
    if (!ThreadsExtractor.isThreadsUrl(request.url)) {
      return _inner.startDownload(taskId, request);
    }

    // For batch-pasted Threads URLs that skipped metadata analysis, resolve
    // the direct MP4 URL on the fly before handing off to yt-dlp.
    final controller = StreamController<DownloadProgressEvent>();
    StreamSubscription<DownloadProgressEvent>? innerSub;

    () async {
      DownloadRequest effectiveRequest = request;
      try {
        controller.add(
          DownloadProgressEvent(
            taskId: taskId,
            type: DownloadEventType.log,
            rawLogLine: '[Threads] Resolving public Threads media URL...',
          ),
        );
        final info = await _threadsExtractor.extract(
          request.url,
          cookiesFile: request.cookiesFile,
          proxyUrl: request.proxyUrl,
        );
        final resolvedUrl = info.isPlaylist && info.entries.isNotEmpty
            ? info.entries.first.url
            : info.url;
        effectiveRequest = DownloadRequest(
          url: resolvedUrl,
          title: request.title == request.url ? info.title : request.title,
          thumbnailUrl: request.thumbnailUrl ?? info.thumbnailUrl,
          mode: request.mode,
          outputDir: request.outputDir,
          formatId: null,
          audioFormatId: null,
          audioStrategy: request.audioStrategy,
          audioBitrateKbps: request.audioBitrateKbps,
          videoContainer: request.videoContainer,
          audioFormat: request.audioFormat,
          embedThumbnail: request.embedThumbnail,
          embedMetadata: request.embedMetadata,
          subtitleLangs: request.subtitleLangs,
          embedSubtitles: request.embedSubtitles,
          clipStart: request.clipStart,
          clipEnd: request.clipEnd,
          filenameTemplate: request.filenameTemplate,
          cookiesFile: request.cookiesFile,
          proxyUrl: request.proxyUrl,
        );
      } catch (_) {
        // Fall through to yt-dlp with original URL.
      }

      innerSub = _inner.startDownload(taskId, effectiveRequest).listen(
        (event) {
          if (!controller.isClosed) controller.add(event);
        },
        onError: (Object err, StackTrace st) {
          if (!controller.isClosed) controller.addError(err, st);
        },
        onDone: () {
          if (!controller.isClosed) controller.close();
        },
      );
    }();

    controller.onCancel = () {
      innerSub?.cancel();
    };

    return controller.stream;
  }

  @override
  Future<void> cancelDownload(String taskId) => _inner.cancelDownload(taskId);

  @override
  Future<String> getEngineVersion() => _inner.getEngineVersion();

  @override
  Future<EngineUpdateResult> updateEngine() => _inner.updateEngine();
}

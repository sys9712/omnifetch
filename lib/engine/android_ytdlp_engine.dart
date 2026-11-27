import 'dart:async';

import 'package:flutter/services.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/ytdlp_args_builder.dart';

/// Android implementation of [DownloaderEngine] bridging to Kotlin
/// `youtubedl-android` + `DownloadForegroundService` via Platform Channels.
class AndroidYtDlpEngine implements DownloaderEngine {
  static const MethodChannel _methodChannel =
      MethodChannel('com.omnifetch.app/engine');
  static const EventChannel _progressChannel =
      EventChannel('com.omnifetch.app/progress');

  Stream<dynamic>? _sharedProgressStream;

  Stream<dynamic> get _rawEvents {
    _sharedProgressStream ??= _progressChannel.receiveBroadcastStream();
    return _sharedProgressStream!;
  }

  @override
  Future<void> initialize() async {
    await _methodChannel.invokeMethod<void>('initialize');
  }

  @override
  Future<MediaInfo> fetchMetadata(
    String url, {
    String? cookiesFile,
    String? proxyUrl,
  }) async {
    try {
      final rawJson = await _methodChannel.invokeMethod<String>(
        'fetchMetadata',
        {
          'url': url,
          'cookiesFile': cookiesFile,
          'proxyUrl': proxyUrl,
        },
      );
      if (rawJson == null || rawJson.trim().isEmpty) {
        throw const EngineException(
          AppErrorCode.unavailable,
          'Empty metadata response from Android engine',
        );
      }
      return MediaInfo.fromYtDlpJson(rawJson, url);
    } on PlatformException catch (e) {
      final msg = e.message ?? e.details?.toString() ?? 'Android engine error';
      throw EngineException(ErrorMapper.classify(msg), msg);
    }
  }

  @override
  Stream<DownloadProgressEvent> startDownload(
    String taskId,
    DownloadRequest request,
  ) {
    final controller = StreamController<DownloadProgressEvent>();
    StreamSubscription<dynamic>? sub;

    () async {
      try {
        controller.add(
          DownloadProgressEvent(
            taskId: taskId,
            type: DownloadEventType.fetching,
          ),
        );

        sub = _rawEvents.listen((dynamic raw) {
          if (raw is! Map) return;
          if (raw['taskId']?.toString() != taskId) return;

          final typeStr = raw['type']?.toString() ?? '';
          final event = _mapAndroidEvent(taskId, typeStr, raw);
          if (event != null && !controller.isClosed) {
            controller.add(event);
            if (event.type == DownloadEventType.completed ||
                event.type == DownloadEventType.failed ||
                event.type == DownloadEventType.canceled) {
              sub?.cancel();
              controller.close();
            }
          }
        });

        final args = YtDlpArgsBuilder.buildDownloadArgs(request);
        await _methodChannel.invokeMethod<void>('startDownload', {
          'taskId': taskId,
          'title': request.title,
          'url': request.url,
          'outputDir': request.outputDir,
          'args': args,
        });
      } on PlatformException catch (e) {
        final msg = e.message ?? 'Android download failed';
        if (!controller.isClosed) {
          controller.add(
            DownloadProgressEvent(
              taskId: taskId,
              type: DownloadEventType.failed,
              errorCode: ErrorMapper.classify(msg),
              errorDetail: msg,
            ),
          );
          await sub?.cancel();
          await controller.close();
        }
      }
    }();

    controller.onCancel = () {
      sub?.cancel();
    };

    return controller.stream;
  }

  @override
  Future<void> cancelDownload(String taskId) async {
    await _methodChannel.invokeMethod<void>('cancelDownload', {
      'taskId': taskId,
    });
  }

  @override
  Future<String> getEngineVersion() async {
    try {
      final version = await _methodChannel.invokeMethod<String>('getVersion');
      return version ?? 'Unknown';
    } catch (_) {
      return 'Unknown';
    }
  }

  @override
  Future<EngineUpdateResult> updateEngine() async {
    final result = await _methodChannel
        .invokeMapMethod<String, dynamic>('updateEngine');
    return EngineUpdateResult(
      updated: result?['updated'] == true,
      version: result?['version']?.toString() ?? 'Unknown',
      message: result?['message']?.toString(),
    );
  }

  DownloadProgressEvent? _mapAndroidEvent(
    String taskId,
    String typeStr,
    Map<dynamic, dynamic> raw,
  ) {
    switch (typeStr) {
      case 'progress':
        final rawLine = raw['line']?.toString();
        if (rawLine != null) {
          final parsed = YtDlpArgsBuilder.parseOutputLine(taskId, rawLine);
          if (parsed != null) return parsed;
        }
        final pct = ((raw['progress'] as num?)?.toDouble() ?? 0.0) / 100.0;
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.progress,
          progress: pct.clamp(0.0, 0.99),
          speedText: raw['speed']?.toString(),
          etaText: raw['eta']?.toString(),
        );
      case 'postProcessing':
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.postProcessing,
          progress: 0.99,
        );
      case 'completed':
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.completed,
          progress: 1.0,
          outputPath: raw['outputPath']?.toString(),
        );
      case 'canceled':
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.canceled,
        );
      case 'failed':
        final detail = raw['error']?.toString() ?? 'Download failed';
        return DownloadProgressEvent(
          taskId: taskId,
          type: DownloadEventType.failed,
          errorCode: ErrorMapper.classify(detail),
          errorDetail: detail,
        );
      default:
        return null;
    }
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/desktop_binary_manager.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/ytdlp_args_builder.dart';
import 'package:omnifetch/state/debug_log_service.dart';

/// Desktop (Windows / macOS / Linux) implementation of [DownloaderEngine]
/// backed by local yt-dlp and FFmpeg processes.
class DesktopYtDlpEngine implements DownloaderEngine {
  DesktopYtDlpEngine({DesktopBinaryManager? binaryManager})
      : _binaryManager = binaryManager ?? DesktopBinaryManager();

  final DesktopBinaryManager _binaryManager;
  final Map<String, Process> _runningProcesses = {};
  final Set<String> _canceledTaskIds = {};

  @override
  Future<void> initialize() async {
    await _binaryManager.ensureBinariesReady();
  }

  @override
  Future<MediaInfo> fetchMetadata(
    String url, {
    String? cookiesFile,
    String? proxyUrl,
  }) async {
    final logger = DebugLogService.instance;
    final ytDlpPath = await _binaryManager.resolveYtDlpPath();
    final args = YtDlpArgsBuilder.buildMetadataArgs(
      url,
      cookiesFile: cookiesFile,
      proxyUrl: proxyUrl,
    );
    logger.log('YTDLP', 'fetchMetadata url=$url');

    final result = await Process.run(
      ytDlpPath,
      args,
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );

    if (result.exitCode != 0) {
      final stderrText = result.stderr.toString().trim();
      logger.logDiagnostic(
        'YTDLP',
        'fetchMetadata exit=${result.exitCode} stderr=$stderrText',
      );
      throw EngineException(ErrorMapper.classify(stderrText), stderrText);
    }

    final stdoutText = result.stdout.toString().trim();
    if (stdoutText.isEmpty) {
      logger.logDiagnostic('YTDLP', 'fetchMetadata empty stdout');
      throw const EngineException(
        AppErrorCode.unavailable,
        'Empty metadata response from yt-dlp',
      );
    }

    try {
      return MediaInfo.fromYtDlpJson(stdoutText, url);
    } catch (e) {
      logger.logDiagnostic('YTDLP', 'fetchMetadata JSON parse error: $e');
      throw EngineException(AppErrorCode.unknown, 'Failed to parse metadata: $e');
    }
  }

  @override
  Stream<DownloadProgressEvent> startDownload(
    String taskId,
    DownloadRequest request,
  ) {
    final controller = StreamController<DownloadProgressEvent>();
    _canceledTaskIds.remove(taskId);

    () async {
      try {
        controller.add(
          DownloadProgressEvent(
            taskId: taskId,
            type: DownloadEventType.fetching,
          ),
        );

        final ytDlpPath = await _binaryManager.resolveYtDlpPath();
        final ffmpegLoc = await _binaryManager.resolveFfmpegLocation();
        final outDir = Directory(request.outputDir);
        if (!await outDir.exists()) {
          await outDir.create(recursive: true);
        }

        final args = YtDlpArgsBuilder.buildDownloadArgs(
          request,
          ffmpegLocation: ffmpegLoc,
        );

        final process = await Process.start(ytDlpPath, args);
        _runningProcesses[taskId] = process;

        final stderrBuffer = StringBuffer();
        String? capturedFinalPath;

        final stdoutDone = process.stdout
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen((line) {
          final event = YtDlpArgsBuilder.parseOutputLine(taskId, line);
          if (event != null) {
            if (event.outputPath != null) {
              capturedFinalPath = event.outputPath;
            }
            if (!controller.isClosed) {
              controller.add(event);
            }
          }
        }).asFuture<void>();

        final stderrDone = process.stderr
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen((line) {
          stderrBuffer.writeln(line);
          if (line.trim().isNotEmpty && !controller.isClosed) {
            controller.add(
              DownloadProgressEvent(
                taskId: taskId,
                type: DownloadEventType.log,
                rawLogLine: line.trim(),
              ),
            );
          }
        }).asFuture<void>();

        final exitCode = await process.exitCode;
        await Future.wait([stdoutDone, stderrDone]);
        _runningProcesses.remove(taskId);

        if (_canceledTaskIds.remove(taskId)) {
          if (!controller.isClosed) {
            controller.add(
              DownloadProgressEvent(
                taskId: taskId,
                type: DownloadEventType.canceled,
              ),
            );
          }
        } else if (exitCode == 0) {
          if (!controller.isClosed) {
            controller.add(
              DownloadProgressEvent(
                taskId: taskId,
                type: DownloadEventType.completed,
                progress: 1.0,
                outputPath: capturedFinalPath,
              ),
            );
          }
        } else {
          final errText = stderrBuffer.toString().trim();
          if (!controller.isClosed) {
            controller.add(
              DownloadProgressEvent(
                taskId: taskId,
                type: DownloadEventType.failed,
                errorCode: ErrorMapper.classify(errText),
                errorDetail: errText,
              ),
            );
          }
        }
      } on EngineException catch (e) {
        if (!controller.isClosed) {
          controller.add(
            DownloadProgressEvent(
              taskId: taskId,
              type: DownloadEventType.failed,
              errorCode: e.code,
              errorDetail: e.rawMessage,
            ),
          );
        }
      } catch (e) {
        if (!controller.isClosed) {
          controller.add(
            DownloadProgressEvent(
              taskId: taskId,
              type: DownloadEventType.failed,
              errorCode: ErrorMapper.classify(e.toString()),
              errorDetail: e.toString(),
            ),
          );
        }
      } finally {
        _runningProcesses.remove(taskId);
        await controller.close();
      }
    }();

    return controller.stream;
  }

  @override
  Future<void> cancelDownload(String taskId) async {
    _canceledTaskIds.add(taskId);
    final process = _runningProcesses.remove(taskId);
    process?.kill(ProcessSignal.sigterm);
  }

  @override
  Future<String> getEngineVersion() async {
    try {
      final ytDlpPath = await _binaryManager.resolveYtDlpPath();
      final result = await Process.run(ytDlpPath, ['--version']);
      if (result.exitCode == 0) {
        return result.stdout.toString().trim();
      }
      return 'Not installed';
    } catch (_) {
      return 'Not installed';
    }
  }

  @override
  Future<EngineUpdateResult> updateEngine() async {
    final current = await getEngineVersion();
    final ytDlpResult = await _binaryManager.updateYtDlp(
      currentVersion: current == 'Not installed' ? null : current,
    );
    await _binaryManager.ensureFfmpegInstalled();
    return ytDlpResult;
  }
}

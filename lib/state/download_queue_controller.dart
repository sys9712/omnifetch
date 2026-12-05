import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/database/app_database.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/state/notification_service.dart';
import 'package:uuid/uuid.dart';

/// Manages the multi-task download queue, concurrency limit, pause/resume,
/// retry, cancellation, and SQLite persistence.
class DownloadQueueController extends StateNotifier<List<DownloadTask>> {
  DownloadQueueController({
    required DownloaderEngine engine,
    required AppDatabase database,
    SystemNotificationService? notificationService,
    bool Function()? notificationsEnabledProvider,
    int Function()? maxConcurrentProvider,
  })  : _downloaderEngine = engine,
        _db = database,
        _notifications = notificationService,
        _notificationsEnabledProvider =
            notificationsEnabledProvider ?? _defaultNotificationsEnabled,
        _maxConcurrentProvider = maxConcurrentProvider ?? _defaultMaxConcurrent,
        super(const []) {
    loadFromDatabase();
  }

  static int _defaultMaxConcurrent() => 2;
  static bool _defaultNotificationsEnabled() => false;

  final DownloaderEngine _downloaderEngine;
  final AppDatabase _db;
  final SystemNotificationService? _notifications;
  final bool Function() _notificationsEnabledProvider;
  final int Function() _maxConcurrentProvider;
  final _uuid = const Uuid();
  final Map<String, StreamSubscription<DownloadProgressEvent>> _subscriptions = {};
  final Set<String> _pausingTaskIds = {};

  Future<void> loadFromDatabase() async {
    final tasks = await _db.getAllTasks();
    if (mounted) {
      state = tasks;
    }
  }

  /// Adds one or more download requests to the queue and starts scheduling.
  Future<void> enqueueAll(List<DownloadRequest> requests) async {
    if (requests.isEmpty) return;
    final newTasks = <DownloadTask>[];
    for (final req in requests) {
      final task = DownloadTask(
        id: _uuid.v4(),
        url: req.url,
        title: req.title,
        thumbnailUrl: req.thumbnailUrl,
        mode: req.mode,
        formatLabel: req.formatLabel,
        formatId: req.formatId,
        audioFormatId: req.audioFormatId,
        audioStrategy: req.audioStrategy,
        audioBitrateKbps: req.audioBitrateKbps,
        videoContainer: req.videoContainer,
        audioFormat: req.audioFormat,
        embedThumbnail: req.embedThumbnail,
        embedMetadata: req.embedMetadata,
        subtitleLangs: req.subtitleLangs,
        embedSubtitles: req.embedSubtitles,
        clipStart: req.clipStart,
        clipEnd: req.clipEnd,
        filenameTemplate: req.filenameTemplate,
        cookiesFile: req.cookiesFile,
        proxyUrl: req.proxyUrl,
        outputDir: req.outputDir,
        status: DownloadTaskStatus.queued,
        createdAt: DateTime.now(),
      );
      newTasks.add(task);
      await _db.upsertTask(task);
    }

    state = [...newTasks.reversed, ...state];
    _scheduleNext();
  }

  Future<void> enqueue(DownloadRequest request) => enqueueAll([request]);

  /// Pauses a running or queued task while preserving `.part` files for resume.
  Future<void> pauseTask(String taskId) async {
    final task = _findTask(taskId);
    if (task == null) return;

    if (task.status == DownloadTaskStatus.queued) {
      await _updateTask(task.copyWith(status: DownloadTaskStatus.paused));
      return;
    }

    if (task.isRunning) {
      _pausingTaskIds.add(taskId);
      await _subscriptions.remove(taskId)?.cancel();
      await _downloaderEngine.cancelDownload(taskId);
      await _updateTask(
        task.copyWith(
          status: DownloadTaskStatus.paused,
          speedText: '',
          etaText: '',
        ),
      );
      _scheduleNext();
    }
  }

  /// Resumes a paused task by re-queuing it (`yt-dlp --continue --part` picks up).
  Future<void> resumeTask(String taskId) async {
    final task = _findTask(taskId);
    if (task == null || task.status != DownloadTaskStatus.paused) return;

    await _updateTask(
      task.copyWith(
        status: DownloadTaskStatus.queued,
        clearError: true,
      ),
    );
    _scheduleNext();
  }

  /// Retries a failed or canceled task.
  Future<void> retryTask(String taskId) async {
    final task = _findTask(taskId);
    if (task == null) return;

    await _updateTask(
      task.copyWith(
        status: DownloadTaskStatus.queued,
        progress: 0.0,
        clearError: true,
      ),
    );
    _scheduleNext();
  }

  /// Cancels a task and cleans up any running process.
  Future<void> cancelTask(String taskId) async {
    final task = _findTask(taskId);
    if (task == null) return;

    _pausingTaskIds.remove(taskId);
    await _subscriptions.remove(taskId)?.cancel();
    if (task.isRunning) {
      await _downloaderEngine.cancelDownload(taskId);
    }
    await _updateTask(
      task.copyWith(
        status: DownloadTaskStatus.canceled,
        speedText: '',
        etaText: '',
      ),
    );
    _scheduleNext();
  }

  /// Removes a task record from the UI and SQLite history.
  Future<void> deleteTask(String taskId, {bool deleteFile = false}) async {
    final task = _findTask(taskId);
    if (task == null) return;

    if (task.isRunning) {
      await cancelTask(taskId);
    }
    if (deleteFile && task.outputPath != null && task.outputPath!.isNotEmpty) {
      final file = File(task.outputPath!);
      if (await file.exists()) {
        try {
          await file.delete();
        } catch (_) {}
      }
    }

    state = state.where((t) => t.id != taskId).toList();
    await _db.deleteTask(taskId);
  }

  /// Clears completed, failed, and canceled tasks from the queue view.
  Future<void> clearFinished() async {
    final toRemove = state
        .where((t) =>
            t.status == DownloadTaskStatus.failed ||
            t.status == DownloadTaskStatus.canceled)
        .toList();
    for (final t in toRemove) {
      await _db.deleteTask(t.id);
    }
    state = state.where((t) => !toRemove.any((r) => r.id == t.id)).toList();
  }

  /// Triggers scheduler when concurrency settings change.
  void nudgeScheduler() => _scheduleNext();

  void _scheduleNext() {
    final maxConcurrent = _maxConcurrentProvider().clamp(1, 5);
    final runningCount = state.where((t) => t.isRunning).length;
    final availableSlots = maxConcurrent - runningCount;
    if (availableSlots <= 0) return;

    // Pick oldest queued tasks first (FIFO).
    final queued = state
        .where((t) => t.status == DownloadTaskStatus.queued)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final task in queued.take(availableSlots)) {
      _startTask(task);
    }
  }

  void _startTask(DownloadTask task) {
    _pausingTaskIds.remove(task.id);
    final starting = task.copyWith(
      status: DownloadTaskStatus.fetching,
      clearError: true,
    );
    _updateTaskInMemory(starting);

    final stream = _downloaderEngine.startDownload(task.id, task.toRequest());
    _subscriptions[task.id] = stream.listen(
      (event) => _handleEvent(event),
      onError: (Object err) async {
        final current = _findTask(task.id);
        if (current == null) return;
        await _updateTask(
          current.copyWith(
            status: DownloadTaskStatus.failed,
            errorCode: ErrorMapper.classify(err.toString()),
            errorDetail: err.toString(),
          ),
        );
        _subscriptions.remove(task.id);
        _scheduleNext();
      },
      onDone: () {
        _subscriptions.remove(task.id);
        _scheduleNext();
      },
    );
  }

  Future<void> _handleEvent(DownloadProgressEvent event) async {
    final current = _findTask(event.taskId);
    if (current == null) return;

    if (_pausingTaskIds.contains(event.taskId)) {
      if (event.type == DownloadEventType.canceled) {
        _pausingTaskIds.remove(event.taskId);
      }
      return;
    }

    switch (event.type) {
      case DownloadEventType.fetching:
        _updateTaskInMemory(current.copyWith(status: DownloadTaskStatus.fetching));
        break;
      case DownloadEventType.progress:
        _updateTaskInMemory(
          current.copyWith(
            status: DownloadTaskStatus.downloading,
            progress: event.progress,
            downloadedBytes: event.downloadedBytes,
            totalBytes: event.totalBytes,
            speedText: event.speedText,
            etaText: event.etaText,
          ),
        );
        break;
      case DownloadEventType.postProcessing:
        _updateTaskInMemory(
          current.copyWith(
            status: DownloadTaskStatus.postProcessing,
            progress: 0.99,
            speedText: '',
            etaText: '',
            logs: event.rawLogLine != null
                ? _appendLog(current.logs, event.rawLogLine!)
                : current.logs,
          ),
        );
        break;
      case DownloadEventType.log:
        if (event.rawLogLine != null && event.rawLogLine!.isNotEmpty) {
          _updateTaskInMemory(
            current.copyWith(logs: _appendLog(current.logs, event.rawLogLine!)),
          );
        }
        break;
      case DownloadEventType.completed:
        int? finalSize = current.totalBytes;
        if (event.outputPath != null && event.outputPath!.isNotEmpty) {
          final f = File(event.outputPath!);
          if (await f.exists()) {
            finalSize = await f.length();
          }
        }
        await _updateTask(
          current.copyWith(
            status: DownloadTaskStatus.completed,
            progress: 1.0,
            outputPath: event.outputPath ?? current.outputPath,
            totalBytes: finalSize,
            speedText: '',
            etaText: '',
            completedAt: DateTime.now(),
          ),
        );
        _subscriptions.remove(event.taskId);
        if (_notificationsEnabledProvider()) {
          unawaited(_notifications?.notifyCompleted(current.title));
        }
        _scheduleNext();
        break;
      case DownloadEventType.canceled:
        await _updateTask(
          current.copyWith(
            status: DownloadTaskStatus.canceled,
            speedText: '',
            etaText: '',
          ),
        );
        _subscriptions.remove(event.taskId);
        _scheduleNext();
        break;
      case DownloadEventType.failed:
        await _updateTask(
          current.copyWith(
            status: DownloadTaskStatus.failed,
            errorCode: event.errorCode ?? AppErrorCode.unknown,
            errorDetail: event.errorDetail,
            speedText: '',
            etaText: '',
          ),
        );
        _subscriptions.remove(event.taskId);
        if (_notificationsEnabledProvider()) {
          unawaited(_notifications?.notifyFailed(current.title));
        }
        _scheduleNext();
        break;
    }
  }

  DownloadTask? _findTask(String id) {
    for (final t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  void _updateTaskInMemory(DownloadTask updated) {
    if (!mounted) return;
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
  }

  List<String> _appendLog(List<String> existing, String line) {
    const maxLines = 120;
    final next = [...existing, line];
    if (next.length > maxLines) {
      return next.sublist(next.length - maxLines);
    }
    return next;
  }

  Future<void> _updateTask(DownloadTask updated) async {
    _updateTaskInMemory(updated);
    await _db.upsertTask(updated);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}

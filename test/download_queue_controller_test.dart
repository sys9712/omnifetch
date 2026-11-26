import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:omnifetch/data/database/app_database.dart';
import 'package:omnifetch/data/error_mapper.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/state/download_queue_controller.dart';

class MockDownloaderEngine extends Mock implements DownloaderEngine {}

void main() {
  late AppDatabase db;
  late MockDownloaderEngine engine;

  setUpAll(() {
    registerFallbackValue(
      const DownloadRequest(
        url: 'https://example.com',
        title: 'fallback',
        mode: DownloadMode.video,
        outputDir: '/tmp',
      ),
    );
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    engine = MockDownloaderEngine();
    when(() => engine.cancelDownload(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await db.close();
  });

  test('enforces max concurrency limit and schedules next task on completion', () async {
    final controllers = <String, StreamController<DownloadProgressEvent>>{};

    when(() => engine.startDownload(any(), any())).thenAnswer((invocation) {
      final taskId = invocation.positionalArguments[0] as String;
      final ctrl = StreamController<DownloadProgressEvent>();
      controllers[taskId] = ctrl;
      return ctrl.stream;
    });

    final queue = DownloadQueueController(
      engine: engine,
      database: db,
      maxConcurrentProvider: () => 1,
    );

    await queue.enqueueAll(const [
      DownloadRequest(
        url: 'https://example.com/1',
        title: 'Video 1',
        mode: DownloadMode.video,
        outputDir: '/tmp',
      ),
      DownloadRequest(
        url: 'https://example.com/2',
        title: 'Video 2',
        mode: DownloadMode.audio,
        outputDir: '/tmp',
      ),
    ]);

    expect(queue.state.length, 2);
    expect(controllers.length, 1);

    final firstTaskId = controllers.keys.first;
    controllers[firstTaskId]!.add(
      DownloadProgressEvent(
        taskId: firstTaskId,
        type: DownloadEventType.completed,
        progress: 1.0,
        outputPath: '/tmp/video1.mp4',
      ),
    );
    await controllers[firstTaskId]!.close();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    // Second task should now be started automatically.
    expect(controllers.length, 2);
    final completed = queue.state.firstWhere((t) => t.id == firstTaskId);
    expect(completed.status, DownloadTaskStatus.completed);

    queue.dispose();
  });

  test('supports pause, resume, and failure retry', () async {
    final controllers = <String, StreamController<DownloadProgressEvent>>{};
    var attempt = 0;

    when(() => engine.startDownload(any(), any())).thenAnswer((invocation) {
      final taskId = invocation.positionalArguments[0] as String;
      attempt++;
      final ctrl = StreamController<DownloadProgressEvent>();
      controllers['$taskId-$attempt'] = ctrl;
      return ctrl.stream;
    });

    final queue = DownloadQueueController(
      engine: engine,
      database: db,
      maxConcurrentProvider: () => 2,
    );

    await queue.enqueue(
      const DownloadRequest(
        url: 'https://example.com/a',
        title: 'Clip A',
        mode: DownloadMode.video,
        outputDir: '/tmp',
      ),
    );

    final taskId = queue.state.first.id;
    await queue.pauseTask(taskId);
    expect(queue.state.first.status, DownloadTaskStatus.paused);

    await queue.resumeTask(taskId);
    expect(queue.state.first.isRunning, isTrue);

    controllers['$taskId-2']!.add(
      DownloadProgressEvent(
        taskId: taskId,
        type: DownloadEventType.failed,
        errorCode: AppErrorCode.network,
        errorDetail: 'Connection reset',
      ),
    );
    await controllers['$taskId-2']!.close();
    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(queue.state.first.status, DownloadTaskStatus.failed);
    expect(queue.state.first.errorCode, AppErrorCode.network);

    await queue.retryTask(taskId);
    expect(queue.state.first.isRunning, isTrue);
    expect(attempt, 3);

    queue.dispose();
  });
}

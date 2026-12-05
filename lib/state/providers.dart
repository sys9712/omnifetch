import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/database/app_database.dart';
import 'package:omnifetch/data/models/download_task.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/engine_factory.dart';
import 'package:omnifetch/state/app_update_service.dart';
import 'package:omnifetch/state/download_queue_controller.dart';
import 'package:omnifetch/state/notification_service.dart';
import 'package:omnifetch/state/settings_controller.dart';
import 'package:omnifetch/state/share_intent_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final downloaderEngineProvider = Provider<DownloaderEngine>((ref) {
  return createPlatformEngine();
});

final notificationServiceProvider = Provider<SystemNotificationService>((ref) {
  return SystemNotificationService();
});

final settingsProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
  return SettingsController(ref.watch(appDatabaseProvider));
});

final downloadQueueProvider =
    StateNotifierProvider<DownloadQueueController, List<DownloadTask>>((ref) {
  final controller = DownloadQueueController(
    engine: ref.watch(downloaderEngineProvider),
    database: ref.watch(appDatabaseProvider),
    notificationService: ref.watch(notificationServiceProvider),
    notificationsEnabledProvider: () =>
        ref.read(settingsProvider).enableNotifications,
    maxConcurrentProvider: () => ref.read(settingsProvider).maxConcurrentDownloads,
  );
  ref.listen<int>(
    settingsProvider.select((s) => s.maxConcurrentDownloads),
    (_, _) => controller.nudgeScheduler(),
  );
  return controller;
});

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService();
});

final shareIntentServiceProvider = Provider<ShareIntentService>((ref) {
  final service = ShareIntentService();
  ref.onDispose(service.dispose);
  return service;
});

/// Holds a URL incoming from Android Share Intent or Clipboard quick action
/// so the Discover tab can immediately analyze it.
final pendingAnalyzeUrlProvider = StateProvider<String?>((ref) => null);

/// Cached engine version updated by startup auto-update or manual update in Settings.
final engineVersionProvider = StateProvider<String?>((ref) => null);

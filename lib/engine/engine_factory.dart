import 'dart:io';

import 'package:omnifetch/engine/android_ytdlp_engine.dart';
import 'package:omnifetch/engine/desktop_ytdlp_engine.dart';
import 'package:omnifetch/engine/downloader_engine.dart';
import 'package:omnifetch/engine/threads_aware_engine.dart';

/// Creates the appropriate [DownloaderEngine] for the current runtime OS,
/// wrapped with [ThreadsAwareEngine] for native `threads.com`/`threads.net` support.
DownloaderEngine createPlatformEngine() {
  final baseEngine =
      Platform.isAndroid ? AndroidYtDlpEngine() : DesktopYtDlpEngine();
  return ThreadsAwareEngine(baseEngine);
}

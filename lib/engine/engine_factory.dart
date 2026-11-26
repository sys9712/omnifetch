import 'dart:io';

import 'package:omnifetch/engine/android_ytdlp_engine.dart';
import 'package:omnifetch/engine/desktop_ytdlp_engine.dart';
import 'package:omnifetch/engine/downloader_engine.dart';

/// Creates the appropriate [DownloaderEngine] for the current runtime OS.
DownloaderEngine createPlatformEngine() {
  if (Platform.isAndroid) {
    return AndroidYtDlpEngine();
  }
  return DesktopYtDlpEngine();
}

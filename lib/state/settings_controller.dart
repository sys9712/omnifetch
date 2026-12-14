import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omnifetch/data/database/app_database.dart';
import 'package:omnifetch/data/models/media_info.dart';
import 'package:omnifetch/state/debug_log_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Selectable GUI visual styles for OmniFetch.
enum GuiStyle {
  proBlue,
  emerald,
  amberStudio,
  auroraViolet,
  monochrome,
}

class AppSettings {
  const AppSettings({
    this.downloadDir = '',
    this.maxConcurrentDownloads = 2,
    this.defaultVideoContainer = VideoContainer.mp4,
    this.defaultAudioFormat = AudioFormat.mp3,
    this.filenameTemplate = FilenameTemplate.title,
    this.cookiesFilePath = '',
    this.proxyUrl = '',
    this.guiStyle = GuiStyle.proBlue,
    this.enableNotifications = true,
    this.themeMode = ThemeMode.system,
    this.localeCode,
    this.autoCheckEngineUpdate = true,
    this.debugMode = false,
  });

  final String downloadDir;
  final int maxConcurrentDownloads;
  final VideoContainer defaultVideoContainer;
  final AudioFormat defaultAudioFormat;
  final FilenameTemplate filenameTemplate;
  final String cookiesFilePath;
  final String proxyUrl;
  final GuiStyle guiStyle;
  final bool enableNotifications;
  final ThemeMode themeMode;
  final String? localeCode;
  final bool autoCheckEngineUpdate;
  final bool debugMode;

  String? get effectiveCookiesFile =>
      cookiesFilePath.trim().isEmpty ? null : cookiesFilePath.trim();

  String? get effectiveProxyUrl =>
      proxyUrl.trim().isEmpty ? null : proxyUrl.trim();

  Locale? get locale {
    if (localeCode == null || localeCode!.isEmpty) return null;
    if (localeCode == 'zh_TW') return const Locale('zh', 'TW');
    return Locale(localeCode!);
  }

  AppSettings copyWith({
    String? downloadDir,
    int? maxConcurrentDownloads,
    VideoContainer? defaultVideoContainer,
    AudioFormat? defaultAudioFormat,
    FilenameTemplate? filenameTemplate,
    String? cookiesFilePath,
    String? proxyUrl,
    GuiStyle? guiStyle,
    bool? enableNotifications,
    ThemeMode? themeMode,
    String? localeCode,
    bool clearLocale = false,
    bool? autoCheckEngineUpdate,
    bool? debugMode,
  }) {
    return AppSettings(
      downloadDir: downloadDir ?? this.downloadDir,
      maxConcurrentDownloads: maxConcurrentDownloads ?? this.maxConcurrentDownloads,
      defaultVideoContainer: defaultVideoContainer ?? this.defaultVideoContainer,
      defaultAudioFormat: defaultAudioFormat ?? this.defaultAudioFormat,
      filenameTemplate: filenameTemplate ?? this.filenameTemplate,
      cookiesFilePath: cookiesFilePath ?? this.cookiesFilePath,
      proxyUrl: proxyUrl ?? this.proxyUrl,
      guiStyle: guiStyle ?? this.guiStyle,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      themeMode: themeMode ?? this.themeMode,
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
      autoCheckEngineUpdate: autoCheckEngineUpdate ?? this.autoCheckEngineUpdate,
      debugMode: debugMode ?? this.debugMode,
    );
  }
}

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._db) : super(const AppSettings()) {
    load();
  }

  final AppDatabase _db;

  Future<void> load() async {
    final savedDir = await _db.getSetting('downloadDir');
    final maxConcurrent =
        int.tryParse(await _db.getSetting('maxConcurrentDownloads') ?? '') ?? 2;
    final videoContainerStr = await _db.getSetting('defaultVideoContainer');
    final audioFormatStr = await _db.getSetting('defaultAudioFormat');
    final filenameTemplateStr = await _db.getSetting('filenameTemplate');
    final cookiesFilePath = await _db.getSetting('cookiesFilePath') ?? '';
    final proxyUrl = await _db.getSetting('proxyUrl') ?? '';
    final guiStyleStr = await _db.getSetting('guiStyle');
    final notifyStr = await _db.getSetting('enableNotifications');
    final themeStr = await _db.getSetting('themeMode');
    final localeCode = await _db.getSetting('localeCode');
    final autoUpdateStr = await _db.getSetting('autoCheckEngineUpdate');
    final debugModeStr = await _db.getSetting('debugMode');
    final debugMode = debugModeStr == 'true';
    DebugLogService.instance.setEnabled(debugMode);

    final resolvedDir = (savedDir != null && savedDir.isNotEmpty)
        ? savedDir
        : await resolveDefaultDownloadDir();

    state = AppSettings(
      downloadDir: resolvedDir,
      maxConcurrentDownloads: maxConcurrent.clamp(1, 5),
      defaultVideoContainer: VideoContainer.values.firstWhere(
        (e) => e.name == videoContainerStr,
        orElse: () => VideoContainer.mp4,
      ),
      defaultAudioFormat: AudioFormat.values.firstWhere(
        (e) => e.name == audioFormatStr,
        orElse: () => AudioFormat.mp3,
      ),
      filenameTemplate: FilenameTemplate.values.firstWhere(
        (e) => e.name == filenameTemplateStr,
        orElse: () => FilenameTemplate.title,
      ),
      cookiesFilePath: cookiesFilePath,
      proxyUrl: proxyUrl,
      guiStyle: GuiStyle.values.firstWhere(
        (e) => e.name == guiStyleStr,
        orElse: () => GuiStyle.proBlue,
      ),
      enableNotifications: notifyStr != 'false',
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == themeStr,
        orElse: () => ThemeMode.system,
      ),
      localeCode: (localeCode == null || localeCode.isEmpty) ? null : localeCode,
      autoCheckEngineUpdate: autoUpdateStr != 'false',
      debugMode: debugMode,
    );
  }

  Future<void> setDownloadDir(String dir) async {
    state = state.copyWith(downloadDir: dir);
    await _db.setSetting('downloadDir', dir);
  }

  Future<void> setMaxConcurrent(int value) async {
    final clamped = value.clamp(1, 5);
    state = state.copyWith(maxConcurrentDownloads: clamped);
    await _db.setSetting('maxConcurrentDownloads', clamped.toString());
  }

  Future<void> setDefaultVideoContainer(VideoContainer container) async {
    state = state.copyWith(defaultVideoContainer: container);
    await _db.setSetting('defaultVideoContainer', container.name);
  }

  Future<void> setDefaultAudioFormat(AudioFormat format) async {
    state = state.copyWith(defaultAudioFormat: format);
    await _db.setSetting('defaultAudioFormat', format.name);
  }

  Future<void> setFilenameTemplate(FilenameTemplate template) async {
    state = state.copyWith(filenameTemplate: template);
    await _db.setSetting('filenameTemplate', template.name);
  }

  Future<void> setCookiesFilePath(String path) async {
    state = state.copyWith(cookiesFilePath: path);
    await _db.setSetting('cookiesFilePath', path);
  }

  Future<void> setProxyUrl(String url) async {
    state = state.copyWith(proxyUrl: url);
    await _db.setSetting('proxyUrl', url);
  }

  Future<void> setGuiStyle(GuiStyle style) async {
    state = state.copyWith(guiStyle: style);
    await _db.setSetting('guiStyle', style.name);
  }

  Future<void> setEnableNotifications(bool enabled) async {
    state = state.copyWith(enableNotifications: enabled);
    await _db.setSetting('enableNotifications', enabled.toString());
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _db.setSetting('themeMode', mode.name);
  }

  Future<void> setLocaleCode(String? code) async {
    if (code == null || code.isEmpty) {
      state = state.copyWith(clearLocale: true);
      await _db.setSetting('localeCode', '');
    } else {
      state = state.copyWith(localeCode: code);
      await _db.setSetting('localeCode', code);
    }
  }

  Future<void> setAutoCheckEngineUpdate(bool enabled) async {
    state = state.copyWith(autoCheckEngineUpdate: enabled);
    await _db.setSetting('autoCheckEngineUpdate', enabled.toString());
  }

  Future<void> setDebugMode(bool enabled) async {
    DebugLogService.instance.setEnabled(enabled);
    state = state.copyWith(debugMode: enabled);
    await _db.setSetting('debugMode', enabled.toString());
  }

  static Future<String> resolveDefaultDownloadDir() async {
    try {
      if (Platform.isAndroid) {
        final publicDownloads = Directory('/storage/emulated/0/Download/OmniFetch');
        if (!await publicDownloads.exists()) {
          try {
            await publicDownloads.create(recursive: true);
            return publicDownloads.path;
          } catch (_) {
            // Fall through to app external directory if scoped storage blocks creation.
          }
        } else {
          return publicDownloads.path;
        }
        final ext = await getExternalStorageDirectory();
        if (ext != null) return p.join(ext.path, 'OmniFetch');
      }
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        return p.join(downloads.path, 'OmniFetch');
      }
      final docs = await getApplicationDocumentsDirectory();
      return p.join(docs.path, 'OmniFetch');
    } catch (_) {
      return p.join(Directory.systemTemp.path, 'OmniFetch');
    }
  }
}

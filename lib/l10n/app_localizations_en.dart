// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'OmniFetch';

  @override
  String get navDiscover => 'Download';

  @override
  String get navQueue => 'Queue';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get urlHint => 'Paste video, audio, or playlist URL...';

  @override
  String get batchUrlHint => 'Paste multiple URLs (one per line)...';

  @override
  String get singleMode => 'Single URL';

  @override
  String get batchMode => 'Batch URLs';

  @override
  String batchAddAll(int count) {
    return 'Queue $count URLs';
  }

  @override
  String get paste => 'Paste';

  @override
  String get analyze => 'Analyze';

  @override
  String get analyzing => 'Analyzing link...';

  @override
  String get clipboardDetected => 'Media link detected in clipboard';

  @override
  String get clipboardUse => 'Analyze Now';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get quickBestMp4 => '1-Click Best MP4';

  @override
  String get quickMp3320 => '1-Click 320k MP3';

  @override
  String get modeVideo => 'Video';

  @override
  String get modeAudio => 'Audio Only';

  @override
  String get bestQuality => 'Best Available Quality';

  @override
  String get selectQuality => 'Quality & Format';

  @override
  String get filterAllCodecs => 'All Codecs';

  @override
  String get filterH264Only => 'H.264 Compatible';

  @override
  String get pairedAudioTrack => 'Audio Track';

  @override
  String get autoBestAudio => 'Auto (Best Audio)';

  @override
  String get audioStrategyOriginal => 'Original Stream (Fast, Lossless)';

  @override
  String get audioStrategyTranscode => 'Transcode (Format & Bitrate)';

  @override
  String get audioBitrate => 'Bitrate & Est. Size';

  @override
  String losslessEstimate(String size) {
    return 'Lossless (~$size)';
  }

  @override
  String get colId => 'ID';

  @override
  String get colQuality => 'Quality';

  @override
  String get colCodec => 'Codec';

  @override
  String get colBitrate => 'Bitrate';

  @override
  String get colSize => 'Est. Size';

  @override
  String get containerFormat => 'Container';

  @override
  String get audioFormat => 'Audio Format';

  @override
  String get embedThumbnail => 'Embed cover art';

  @override
  String get embedMetadata => 'Embed title & artist metadata';

  @override
  String get subtitlesSection => 'Subtitles';

  @override
  String get noSubtitlesAvailable => 'No subtitles detected';

  @override
  String get embedSubtitles => 'Embed subtitles into video';

  @override
  String get autoSubTag => 'Auto';

  @override
  String get clipSection => 'Clip Trim (Optional)';

  @override
  String get clipStart => 'Start (MM:SS)';

  @override
  String get clipEnd => 'End (MM:SS)';

  @override
  String get filenameTemplate => 'Filename Template';

  @override
  String get tplTitle => 'Title only (Clean)';

  @override
  String get tplUploaderTitle => 'Uploader - Title';

  @override
  String get tplTitleResolution => 'Title [Resolution]';

  @override
  String get tplTitleId => 'Title [ID]';

  @override
  String get addToQueue => 'Add to Queue';

  @override
  String addSelectedToQueue(int count) {
    return 'Download Selected ($count)';
  }

  @override
  String playlistDetected(int count) {
    return 'Playlist ($count items)';
  }

  @override
  String get selectAll => 'Select All';

  @override
  String get deselectAll => 'Clear';

  @override
  String get queueEmpty => 'No active downloads';

  @override
  String get queueEmptyHint =>
      'Paste a link on the Download tab to get started.';

  @override
  String get showLogs => 'Live Log';

  @override
  String get hideLogs => 'Hide Log';

  @override
  String get noLogsYet => 'Waiting for engine output...';

  @override
  String get historyEmpty => 'No download history yet';

  @override
  String get searchHistory => 'Search history...';

  @override
  String get filterAll => 'All';

  @override
  String get filterVideo => 'Video';

  @override
  String get filterAudio => 'Audio';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusFetching => 'Preparing';

  @override
  String get statusDownloading => 'Downloading';

  @override
  String get statusPostProcessing => 'Converting / Merging';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCanceled => 'Canceled';

  @override
  String get actionPause => 'Pause';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionOpenFile => 'Open File';

  @override
  String get actionOpenFolder => 'Show in Folder';

  @override
  String get actionDelete => 'Delete';

  @override
  String get clearCompleted => 'Clear Finished';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsDownloadDir => 'Download Folder';

  @override
  String get settingsDefaultDir => 'Default Downloads folder';

  @override
  String get settingsMaxConcurrent => 'Max Concurrent Downloads';

  @override
  String get settingsDefaultVideoContainer => 'Default Video Container';

  @override
  String get settingsDefaultAudioFormat => 'Default Audio Format';

  @override
  String get settingsNetworkAuth => 'Network & Authentication';

  @override
  String get settingsCookiesFile => 'Cookies File (cookies.txt)';

  @override
  String get settingsCookiesNotSet => 'Not configured (public links only)';

  @override
  String get settingsClear => 'Clear';

  @override
  String get settingsProxy => 'Proxy URL';

  @override
  String get settingsProxyHint => 'e.g. http://127.0.0.1:7890 or socks5://...';

  @override
  String get settingsAppearance => 'Appearance & Language';

  @override
  String get settingsGuiStyle => 'GUI Style';

  @override
  String get styleProBlue => 'Pro Slate Blue';

  @override
  String get styleEmerald => 'Emerald Minimal';

  @override
  String get styleAmberStudio => 'Amber Studio';

  @override
  String get styleAuroraViolet => 'Aurora Violet';

  @override
  String get styleMonochrome => 'Pure Monochrome';

  @override
  String get settingsNotifications => 'System Notifications (Done / Failed)';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get langSystem => 'System Default';

  @override
  String get settingsEngine => 'Download Engine (yt-dlp)';

  @override
  String get engineVersion => 'Current Version';

  @override
  String get engineUpdateNow => 'Update Engine';

  @override
  String get engineUpdating => 'Updating engine...';

  @override
  String get engineAutoUpdate => 'Check for engine updates on startup';

  @override
  String get engineSetupTitle => 'Setting Up Download Engine';

  @override
  String get engineSetupDesc =>
      'Downloading the latest yt-dlp engine for first-time setup. The app will open automatically once ready...';

  @override
  String get engineRequiredTitle => 'Download Engine Required';

  @override
  String get engineRequiredDesc =>
      'The yt-dlp engine could not be downloaded or verified. Please check your internet connection and download the engine to continue.';

  @override
  String get engineDownloadRetry => 'Download Engine';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsDebug => 'Diagnostics & Debug';

  @override
  String get debugModeTitle => 'Debug Mode (Verbose Logs)';

  @override
  String get debugModeSubtitle =>
      'Record detailed request/parser diagnostics to log file and show technical details on errors';

  @override
  String get debugLogFile => 'Debug Log File';

  @override
  String get debugViewLog => 'View / Copy Log';

  @override
  String get debugExportLog => 'Export to Downloads';

  @override
  String get debugOpenLog => 'Open Log File';

  @override
  String get debugClearLog => 'Clear Log';

  @override
  String get debugLogCopied => 'Debug log copied to clipboard';

  @override
  String get debugLogCleared => 'Debug log cleared';

  @override
  String get debugLogEmpty =>
      'No debug logs recorded yet. Enable Debug Mode and retry the action.';

  @override
  String debugLogExported(String path) {
    return 'Exported log to: $path';
  }

  @override
  String get appVersion => 'App Version';

  @override
  String get checkAppUpdate => 'Check for App Updates';

  @override
  String get upToDate => 'Already up to date';

  @override
  String updateAvailable(String version) {
    return 'New version available: $version';
  }

  @override
  String get taskAdded => 'Added to download queue';

  @override
  String tasksAdded(int count) {
    return 'Added $count items to queue';
  }

  @override
  String get errorInvalidUrl => 'Please enter a valid http/https URL.';

  @override
  String get errorLoginRequired =>
      'This media requires sign-in or age verification. Configure cookies.txt in Settings to unlock.';

  @override
  String get errorGeoBlocked => 'This media is not available in your region.';

  @override
  String get errorUnavailable => 'Video is private, deleted, or unavailable.';

  @override
  String get errorDrmProtected =>
      'This content is DRM-protected and cannot be downloaded.';

  @override
  String get errorExtractorOutdated =>
      'Platform extractor may be outdated. Try updating the engine in Settings.';

  @override
  String get errorNetwork =>
      'Network error or timeout. Please check your connection and retry.';

  @override
  String get errorRateLimited =>
      'Rate limited by the platform (HTTP 429). Please import a logged-in cookies.txt in Settings, or wait / switch network (proxy) and retry.';

  @override
  String get errorBinaryMissing =>
      'Download engine binary (yt-dlp/FFmpeg) is missing. Try updating the engine in Settings.';

  @override
  String errorUnknown(String detail) {
    return 'Download failed: $detail';
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'OmniFetch'**
  String get appTitle;

  /// No description provided for @navDiscover.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get navDiscover;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navQueue;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @urlHint.
  ///
  /// In en, this message translates to:
  /// **'Paste video, audio, or playlist URL...'**
  String get urlHint;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @analyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get analyze;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing link...'**
  String get analyzing;

  /// No description provided for @clipboardDetected.
  ///
  /// In en, this message translates to:
  /// **'Media link detected in clipboard'**
  String get clipboardDetected;

  /// No description provided for @clipboardUse.
  ///
  /// In en, this message translates to:
  /// **'Analyze Now'**
  String get clipboardUse;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @modeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get modeVideo;

  /// No description provided for @modeAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio Only'**
  String get modeAudio;

  /// No description provided for @bestQuality.
  ///
  /// In en, this message translates to:
  /// **'Best Available Quality'**
  String get bestQuality;

  /// No description provided for @selectQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality & Format'**
  String get selectQuality;

  /// No description provided for @containerFormat.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get containerFormat;

  /// No description provided for @audioFormat.
  ///
  /// In en, this message translates to:
  /// **'Audio Format'**
  String get audioFormat;

  /// No description provided for @embedThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Embed cover art'**
  String get embedThumbnail;

  /// No description provided for @embedMetadata.
  ///
  /// In en, this message translates to:
  /// **'Embed title & artist metadata'**
  String get embedMetadata;

  /// No description provided for @addToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to Queue'**
  String get addToQueue;

  /// No description provided for @addSelectedToQueue.
  ///
  /// In en, this message translates to:
  /// **'Download Selected ({count})'**
  String addSelectedToQueue(int count);

  /// No description provided for @playlistDetected.
  ///
  /// In en, this message translates to:
  /// **'Playlist ({count} items)'**
  String playlistDetected(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get deselectAll;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active downloads'**
  String get queueEmpty;

  /// No description provided for @queueEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link on the Download tab to get started.'**
  String get queueEmptyHint;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No download history yet'**
  String get historyEmpty;

  /// No description provided for @searchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history...'**
  String get searchHistory;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusFetching.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get statusFetching;

  /// No description provided for @statusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get statusDownloading;

  /// No description provided for @statusPostProcessing.
  ///
  /// In en, this message translates to:
  /// **'Converting / Merging'**
  String get statusPostProcessing;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get statusCanceled;

  /// No description provided for @actionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get actionPause;

  /// No description provided for @actionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get actionResume;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open File'**
  String get actionOpenFile;

  /// No description provided for @actionOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in Folder'**
  String get actionOpenFolder;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @clearCompleted.
  ///
  /// In en, this message translates to:
  /// **'Clear Finished'**
  String get clearCompleted;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @settingsDownloadDir.
  ///
  /// In en, this message translates to:
  /// **'Download Folder'**
  String get settingsDownloadDir;

  /// No description provided for @settingsDefaultDir.
  ///
  /// In en, this message translates to:
  /// **'Default Downloads folder'**
  String get settingsDefaultDir;

  /// No description provided for @settingsMaxConcurrent.
  ///
  /// In en, this message translates to:
  /// **'Max Concurrent Downloads'**
  String get settingsMaxConcurrent;

  /// No description provided for @settingsDefaultVideoContainer.
  ///
  /// In en, this message translates to:
  /// **'Default Video Container'**
  String get settingsDefaultVideoContainer;

  /// No description provided for @settingsDefaultAudioFormat.
  ///
  /// In en, this message translates to:
  /// **'Default Audio Format'**
  String get settingsDefaultAudioFormat;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance & Language'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get langSystem;

  /// No description provided for @settingsEngine.
  ///
  /// In en, this message translates to:
  /// **'Download Engine (yt-dlp)'**
  String get settingsEngine;

  /// No description provided for @engineVersion.
  ///
  /// In en, this message translates to:
  /// **'Current Version'**
  String get engineVersion;

  /// No description provided for @engineUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Engine'**
  String get engineUpdateNow;

  /// No description provided for @engineUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating engine...'**
  String get engineUpdating;

  /// No description provided for @engineAutoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for engine updates on startup'**
  String get engineAutoUpdate;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About & App Updates'**
  String get settingsAbout;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @checkAppUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for App Updates'**
  String get checkAppUpdate;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Already up to date'**
  String get upToDate;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New version available: {version}'**
  String updateAvailable(String version);

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to download queue'**
  String get taskAdded;

  /// No description provided for @tasksAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count} items to queue'**
  String tasksAdded(int count);

  /// No description provided for @errorInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid http/https URL.'**
  String get errorInvalidUrl;

  /// No description provided for @errorLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'This media requires sign-in or age verification (cookie support is planned for v2).'**
  String get errorLoginRequired;

  /// No description provided for @errorGeoBlocked.
  ///
  /// In en, this message translates to:
  /// **'This media is not available in your region.'**
  String get errorGeoBlocked;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video is private, deleted, or unavailable.'**
  String get errorUnavailable;

  /// No description provided for @errorDrmProtected.
  ///
  /// In en, this message translates to:
  /// **'This content is DRM-protected and cannot be downloaded.'**
  String get errorDrmProtected;

  /// No description provided for @errorExtractorOutdated.
  ///
  /// In en, this message translates to:
  /// **'Platform extractor may be outdated. Try updating the engine in Settings.'**
  String get errorExtractorOutdated;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error or timeout. Please check your connection and retry.'**
  String get errorNetwork;

  /// No description provided for @errorBinaryMissing.
  ///
  /// In en, this message translates to:
  /// **'Download engine binary (yt-dlp/FFmpeg) is missing. Try updating the engine in Settings.'**
  String get errorBinaryMissing;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {detail}'**
  String errorUnknown(String detail);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

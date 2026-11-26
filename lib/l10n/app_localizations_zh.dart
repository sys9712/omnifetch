// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'OmniFetch';

  @override
  String get navDiscover => '下載';

  @override
  String get navQueue => '佇列';

  @override
  String get navHistory => '歷史';

  @override
  String get navSettings => '設定';

  @override
  String get urlHint => '貼上影片、音訊或播放清單連結...';

  @override
  String get paste => '貼上';

  @override
  String get analyze => '解析連結';

  @override
  String get analyzing => '正在解析連結...';

  @override
  String get clipboardDetected => '偵測到剪貼簿中有影音連結';

  @override
  String get clipboardUse => '立即解析';

  @override
  String get dismiss => '略過';

  @override
  String get modeVideo => '影片';

  @override
  String get modeAudio => '純音訊';

  @override
  String get bestQuality => '自動選擇最佳畫質';

  @override
  String get selectQuality => '畫質與格式';

  @override
  String get containerFormat => '封裝格式';

  @override
  String get audioFormat => '音訊格式';

  @override
  String get embedThumbnail => '嵌入封面圖片';

  @override
  String get embedMetadata => '寫入標題與作者資訊';

  @override
  String get addToQueue => '加入下載佇列';

  @override
  String addSelectedToQueue(int count) {
    return '下載已勾選項目 ($count)';
  }

  @override
  String playlistDetected(int count) {
    return '播放清單（共 $count 筆）';
  }

  @override
  String get selectAll => '全選';

  @override
  String get deselectAll => '清除勾選';

  @override
  String get queueEmpty => '目前沒有下載中的任務';

  @override
  String get queueEmptyHint => '請在「下載」頁籤貼上連結開始使用。';

  @override
  String get historyEmpty => '尚無下載歷史紀錄';

  @override
  String get searchHistory => '搜尋歷史紀錄...';

  @override
  String get statusQueued => '排隊中';

  @override
  String get statusFetching => '準備中';

  @override
  String get statusDownloading => '下載中';

  @override
  String get statusPostProcessing => '轉檔／合併中';

  @override
  String get statusPaused => '已暫停';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusFailed => '下載失敗';

  @override
  String get statusCanceled => '已取消';

  @override
  String get actionPause => '暫停';

  @override
  String get actionResume => '續傳';

  @override
  String get actionRetry => '重試';

  @override
  String get actionCancel => '取消';

  @override
  String get actionOpenFile => '開啟檔案';

  @override
  String get actionOpenFolder => '開啟資料夾';

  @override
  String get actionDelete => '刪除';

  @override
  String get clearCompleted => '清除已結束';

  @override
  String get settingsGeneral => '一般設定';

  @override
  String get settingsDownloadDir => '預設下載資料夾';

  @override
  String get settingsDefaultDir => '系統預設下載資料夾';

  @override
  String get settingsMaxConcurrent => '同時下載數量上限';

  @override
  String get settingsDefaultVideoContainer => '預設影片格式';

  @override
  String get settingsDefaultAudioFormat => '預設音訊格式';

  @override
  String get settingsAppearance => '外觀與語言';

  @override
  String get settingsTheme => '主題外觀';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色模式';

  @override
  String get themeDark => '深色模式';

  @override
  String get settingsLanguage => '介面語言';

  @override
  String get langSystem => '跟隨系統';

  @override
  String get settingsEngine => '下載引擎（yt-dlp）';

  @override
  String get engineVersion => '目前版本';

  @override
  String get engineUpdateNow => '立即更新引擎';

  @override
  String get engineUpdating => '正在更新引擎...';

  @override
  String get engineAutoUpdate => '啟動時自動檢查引擎更新';

  @override
  String get settingsAbout => '關於與版本更新';

  @override
  String get appVersion => '應用程式版本';

  @override
  String get checkAppUpdate => '檢查 App 新版本';

  @override
  String get upToDate => '已是最新版本';

  @override
  String updateAvailable(String version) {
    return '發現新版本：$version';
  }

  @override
  String get taskAdded => '已加入下載佇列';

  @override
  String tasksAdded(int count) {
    return '已將 $count 筆項目加入佇列';
  }

  @override
  String get errorInvalidUrl => '請輸入有效的 http/https 連結。';

  @override
  String get errorLoginRequired => '此影音需要登入或年齡驗證（Cookies 支援預計於 v2 提供）。';

  @override
  String get errorGeoBlocked => '此影音在目前地區無法存取。';

  @override
  String get errorUnavailable => '影片為私人、已刪除或網址無效。';

  @override
  String get errorDrmProtected => '此內容受 DRM 保護，不支援下載。';

  @override
  String get errorExtractorOutdated => '平台規則可能已改版，請至「設定」點擊「立即更新引擎」後重試。';

  @override
  String get errorNetwork => '網路連線異常或逾時，請檢查網路狀態後重試。';

  @override
  String get errorBinaryMissing => '找不到下載引擎執行檔（yt-dlp / FFmpeg），請至設定更新引擎。';

  @override
  String errorUnknown(String detail) {
    return '下載失敗：$detail';
  }
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appTitle => 'OmniFetch';

  @override
  String get navDiscover => '下載';

  @override
  String get navQueue => '佇列';

  @override
  String get navHistory => '歷史';

  @override
  String get navSettings => '設定';

  @override
  String get urlHint => '貼上影片、音訊或播放清單連結...';

  @override
  String get paste => '貼上';

  @override
  String get analyze => '解析連結';

  @override
  String get analyzing => '正在解析連結...';

  @override
  String get clipboardDetected => '偵測到剪貼簿中有影音連結';

  @override
  String get clipboardUse => '立即解析';

  @override
  String get dismiss => '略過';

  @override
  String get modeVideo => '影片';

  @override
  String get modeAudio => '純音訊';

  @override
  String get bestQuality => '自動選擇最佳畫質';

  @override
  String get selectQuality => '畫質與格式';

  @override
  String get containerFormat => '封裝格式';

  @override
  String get audioFormat => '音訊格式';

  @override
  String get embedThumbnail => '嵌入封面圖片';

  @override
  String get embedMetadata => '寫入標題與作者資訊';

  @override
  String get addToQueue => '加入下載佇列';

  @override
  String addSelectedToQueue(int count) {
    return '下載已勾選項目 ($count)';
  }

  @override
  String playlistDetected(int count) {
    return '播放清單（共 $count 筆）';
  }

  @override
  String get selectAll => '全選';

  @override
  String get deselectAll => '清除勾選';

  @override
  String get queueEmpty => '目前沒有下載中的任務';

  @override
  String get queueEmptyHint => '請在「下載」頁籤貼上連結開始使用。';

  @override
  String get historyEmpty => '尚無下載歷史紀錄';

  @override
  String get searchHistory => '搜尋歷史紀錄...';

  @override
  String get statusQueued => '排隊中';

  @override
  String get statusFetching => '準備中';

  @override
  String get statusDownloading => '下載中';

  @override
  String get statusPostProcessing => '轉檔／合併中';

  @override
  String get statusPaused => '已暫停';

  @override
  String get statusCompleted => '已完成';

  @override
  String get statusFailed => '下載失敗';

  @override
  String get statusCanceled => '已取消';

  @override
  String get actionPause => '暫停';

  @override
  String get actionResume => '續傳';

  @override
  String get actionRetry => '重試';

  @override
  String get actionCancel => '取消';

  @override
  String get actionOpenFile => '開啟檔案';

  @override
  String get actionOpenFolder => '開啟資料夾';

  @override
  String get actionDelete => '刪除';

  @override
  String get clearCompleted => '清除已結束';

  @override
  String get settingsGeneral => '一般設定';

  @override
  String get settingsDownloadDir => '預設下載資料夾';

  @override
  String get settingsDefaultDir => '系統預設下載資料夾';

  @override
  String get settingsMaxConcurrent => '同時下載數量上限';

  @override
  String get settingsDefaultVideoContainer => '預設影片格式';

  @override
  String get settingsDefaultAudioFormat => '預設音訊格式';

  @override
  String get settingsAppearance => '外觀與語言';

  @override
  String get settingsTheme => '主題外觀';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色模式';

  @override
  String get themeDark => '深色模式';

  @override
  String get settingsLanguage => '介面語言';

  @override
  String get langSystem => '跟隨系統';

  @override
  String get settingsEngine => '下載引擎（yt-dlp）';

  @override
  String get engineVersion => '目前版本';

  @override
  String get engineUpdateNow => '立即更新引擎';

  @override
  String get engineUpdating => '正在更新引擎...';

  @override
  String get engineAutoUpdate => '啟動時自動檢查引擎更新';

  @override
  String get settingsAbout => '關於與版本更新';

  @override
  String get appVersion => '應用程式版本';

  @override
  String get checkAppUpdate => '檢查 App 新版本';

  @override
  String get upToDate => '已是最新版本';

  @override
  String updateAvailable(String version) {
    return '發現新版本：$version';
  }

  @override
  String get taskAdded => '已加入下載佇列';

  @override
  String tasksAdded(int count) {
    return '已將 $count 筆項目加入佇列';
  }

  @override
  String get errorInvalidUrl => '請輸入有效的 http/https 連結。';

  @override
  String get errorLoginRequired => '此影音需要登入或年齡驗證（Cookies 支援預計於 v2 提供）。';

  @override
  String get errorGeoBlocked => '此影音在目前地區無法存取。';

  @override
  String get errorUnavailable => '影片為私人、已刪除或網址無效。';

  @override
  String get errorDrmProtected => '此內容受 DRM 保護，不支援下載。';

  @override
  String get errorExtractorOutdated => '平台規則可能已改版，請至「設定」點擊「立即更新引擎」後重試。';

  @override
  String get errorNetwork => '網路連線異常或逾時，請檢查網路狀態後重試。';

  @override
  String get errorBinaryMissing => '找不到下載引擎執行檔（yt-dlp / FFmpeg），請至設定更新引擎。';

  @override
  String errorUnknown(String detail) {
    return '下載失敗：$detail';
  }
}

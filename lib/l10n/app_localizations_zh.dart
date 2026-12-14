// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '萬象流影';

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
  String get batchUrlHint => '一次貼上多個連結（每行一個網址）...';

  @override
  String get singleMode => '單一連結';

  @override
  String get batchMode => '批次多連結';

  @override
  String batchAddAll(int count) {
    return '批次加入 $count 筆連結';
  }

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
  String get quickBestMp4 => '一鍵最佳 MP4';

  @override
  String get quickMp3320 => '一鍵 320k MP3';

  @override
  String get modeVideo => '影片';

  @override
  String get modeAudio => '純音訊';

  @override
  String get bestQuality => '自動選擇最佳畫質';

  @override
  String get selectQuality => '畫質與格式';

  @override
  String get filterAllCodecs => '全部編碼';

  @override
  String get filterH264Only => '僅相容 H.264';

  @override
  String get pairedAudioTrack => '搭配音軌';

  @override
  String get autoBestAudio => '自動（最佳音軌）';

  @override
  String get audioStrategyOriginal => '原始音軌直下（免轉檔最快）';

  @override
  String get audioStrategyTranscode => '轉檔輸出（自選格式與位元率）';

  @override
  String get audioBitrate => '位元率與預估大小';

  @override
  String losslessEstimate(String size) {
    return '無損（約 $size）';
  }

  @override
  String get colId => 'ID';

  @override
  String get colQuality => '畫質／規格';

  @override
  String get colCodec => '編碼';

  @override
  String get colBitrate => '位元率';

  @override
  String get colSize => '預估大小';

  @override
  String get containerFormat => '封裝格式';

  @override
  String get audioFormat => '音訊格式';

  @override
  String get embedThumbnail => '嵌入封面圖片';

  @override
  String get embedMetadata => '寫入標題與作者資訊';

  @override
  String get subtitlesSection => '字幕下載';

  @override
  String get noSubtitlesAvailable => '此影片無可用字幕';

  @override
  String get embedSubtitles => '將字幕直接封裝進影片';

  @override
  String get autoSubTag => '自動';

  @override
  String get clipSection => '片段裁切（選填）';

  @override
  String get clipStart => '開始（分:秒）';

  @override
  String get clipEnd => '結束（分:秒）';

  @override
  String get filenameTemplate => '檔名命名規則';

  @override
  String get tplTitle => '僅標題（乾淨檔名）';

  @override
  String get tplUploaderTitle => '作者 - 標題';

  @override
  String get tplTitleResolution => '標題 [解析度]';

  @override
  String get tplTitleId => '標題 [影片ID]';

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
  String get showLogs => '即時日誌';

  @override
  String get hideLogs => '收合日誌';

  @override
  String get noLogsYet => '等待引擎輸出日誌...';

  @override
  String get historyEmpty => '尚無下載歷史紀錄';

  @override
  String get searchHistory => '搜尋歷史紀錄...';

  @override
  String get filterAll => '全部';

  @override
  String get filterVideo => '影片';

  @override
  String get filterAudio => '音訊';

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
  String get settingsNetworkAuth => '網路與驗證（Cookies / Proxy）';

  @override
  String get settingsCookiesFile => 'Cookies 檔案（cookies.txt）';

  @override
  String get settingsCookiesNotSet => '尚未匯入（僅下載公開連結）';

  @override
  String get settingsClear => '清除';

  @override
  String get settingsProxy => '代理伺服器（Proxy URL）';

  @override
  String get settingsProxyHint => '例如 http://127.0.0.1:7890 或 socks5://...';

  @override
  String get settingsAppearance => '外觀與語言';

  @override
  String get settingsGuiStyle => '介面風格';

  @override
  String get styleProBlue => '專業深藍';

  @override
  String get styleEmerald => '翡翠極簡';

  @override
  String get styleAmberStudio => '暖金工坊';

  @override
  String get styleAuroraViolet => '極光紫韻';

  @override
  String get styleMonochrome => '極簡純粹（單色）';

  @override
  String get settingsNotifications => '系統通知（下載完成／失敗）';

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
  String get engineSetupTitle => '正在準備下載引擎';

  @override
  String get engineSetupDesc => '首次使用正在自動下載最新版 yt-dlp 下載引擎，完成驗證後將自動開啟主畫面...';

  @override
  String get engineRequiredTitle => '需要下載引擎才能使用';

  @override
  String get engineRequiredDesc =>
      '尚未完成 yt-dlp 下載引擎的下載或驗證。請確認網路連線正常後，點擊下方按鈕下載引擎才能進入下載介面。';

  @override
  String get engineDownloadRetry => '下載／重試安裝引擎';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsDebug => '除錯與診斷日誌';

  @override
  String get debugModeTitle => '除錯模式（詳細記錄 Log 檔）';

  @override
  String get debugModeSubtitle => '將解析流程、HTTP 回應與錯誤細節寫入 Log 檔，並在錯誤訊息顯示除錯細節';

  @override
  String get debugLogFile => '除錯 Log 檔案位置';

  @override
  String get debugViewLog => '檢視／複製 Log';

  @override
  String get debugExportLog => '匯出至下載資料夾';

  @override
  String get debugOpenLog => '開啟 Log 檔';

  @override
  String get debugClearLog => '清除 Log';

  @override
  String get debugLogCopied => '已複製除錯 Log 到剪貼簿';

  @override
  String get debugLogCleared => '已清除除錯 Log';

  @override
  String get debugLogEmpty => '目前尚無除錯紀錄。請先開啟除錯模式後再重試一次解析。';

  @override
  String debugLogExported(String path) {
    return '已匯出 Log 至：$path';
  }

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
  String get errorLoginRequired => '此影音需要登入或年齡驗證，請至「設定」匯入 cookies.txt 後重試。';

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
  String get errorRateLimited =>
      '平台暫時限制了未登入連線的請求次數（HTTP 429）。請於「設定」匯入已登入的 cookies.txt，或稍候／切換網路（代理）後重試。';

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
  String get appTitle => '萬象流影';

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
  String get batchUrlHint => '一次貼上多個連結（每行一個網址）...';

  @override
  String get singleMode => '單一連結';

  @override
  String get batchMode => '批次多連結';

  @override
  String batchAddAll(int count) {
    return '批次加入 $count 筆連結';
  }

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
  String get quickBestMp4 => '一鍵最佳 MP4';

  @override
  String get quickMp3320 => '一鍵 320k MP3';

  @override
  String get modeVideo => '影片';

  @override
  String get modeAudio => '純音訊';

  @override
  String get bestQuality => '自動選擇最佳畫質';

  @override
  String get selectQuality => '畫質與格式';

  @override
  String get filterAllCodecs => '全部編碼';

  @override
  String get filterH264Only => '僅相容 H.264';

  @override
  String get pairedAudioTrack => '搭配音軌';

  @override
  String get autoBestAudio => '自動（最佳音軌）';

  @override
  String get audioStrategyOriginal => '原始音軌直下（免轉檔最快）';

  @override
  String get audioStrategyTranscode => '轉檔輸出（自選格式與位元率）';

  @override
  String get audioBitrate => '位元率與預估大小';

  @override
  String losslessEstimate(String size) {
    return '無損（約 $size）';
  }

  @override
  String get colId => 'ID';

  @override
  String get colQuality => '畫質／規格';

  @override
  String get colCodec => '編碼';

  @override
  String get colBitrate => '位元率';

  @override
  String get colSize => '預估大小';

  @override
  String get containerFormat => '封裝格式';

  @override
  String get audioFormat => '音訊格式';

  @override
  String get embedThumbnail => '嵌入封面圖片';

  @override
  String get embedMetadata => '寫入標題與作者資訊';

  @override
  String get subtitlesSection => '字幕下載';

  @override
  String get noSubtitlesAvailable => '此影片無可用字幕';

  @override
  String get embedSubtitles => '將字幕直接封裝進影片';

  @override
  String get autoSubTag => '自動';

  @override
  String get clipSection => '片段裁切（選填）';

  @override
  String get clipStart => '開始（分:秒）';

  @override
  String get clipEnd => '結束（分:秒）';

  @override
  String get filenameTemplate => '檔名命名規則';

  @override
  String get tplTitle => '僅標題（乾淨檔名）';

  @override
  String get tplUploaderTitle => '作者 - 標題';

  @override
  String get tplTitleResolution => '標題 [解析度]';

  @override
  String get tplTitleId => '標題 [影片ID]';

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
  String get showLogs => '即時日誌';

  @override
  String get hideLogs => '收合日誌';

  @override
  String get noLogsYet => '等待引擎輸出日誌...';

  @override
  String get historyEmpty => '尚無下載歷史紀錄';

  @override
  String get searchHistory => '搜尋歷史紀錄...';

  @override
  String get filterAll => '全部';

  @override
  String get filterVideo => '影片';

  @override
  String get filterAudio => '音訊';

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
  String get settingsNetworkAuth => '網路與驗證（Cookies / Proxy）';

  @override
  String get settingsCookiesFile => 'Cookies 檔案（cookies.txt）';

  @override
  String get settingsCookiesNotSet => '尚未匯入（僅下載公開連結）';

  @override
  String get settingsClear => '清除';

  @override
  String get settingsProxy => '代理伺服器（Proxy URL）';

  @override
  String get settingsProxyHint => '例如 http://127.0.0.1:7890 或 socks5://...';

  @override
  String get settingsAppearance => '外觀與語言';

  @override
  String get settingsGuiStyle => '介面風格';

  @override
  String get styleProBlue => '專業深藍';

  @override
  String get styleEmerald => '翡翠極簡';

  @override
  String get styleAmberStudio => '暖金工坊';

  @override
  String get styleAuroraViolet => '極光紫韻';

  @override
  String get styleMonochrome => '極簡純粹（單色）';

  @override
  String get settingsNotifications => '系統通知（下載完成／失敗）';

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
  String get engineSetupTitle => '正在準備下載引擎';

  @override
  String get engineSetupDesc => '首次使用正在自動下載最新版 yt-dlp 下載引擎，完成驗證後將自動開啟主畫面...';

  @override
  String get engineRequiredTitle => '需要下載引擎才能使用';

  @override
  String get engineRequiredDesc =>
      '尚未完成 yt-dlp 下載引擎的下載或驗證。請確認網路連線正常後，點擊下方按鈕下載引擎才能進入下載介面。';

  @override
  String get engineDownloadRetry => '下載／重試安裝引擎';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsDebug => '除錯與診斷日誌';

  @override
  String get debugModeTitle => '除錯模式（詳細記錄 Log 檔）';

  @override
  String get debugModeSubtitle => '將解析流程、HTTP 回應與錯誤細節寫入 Log 檔，並在錯誤訊息顯示除錯細節';

  @override
  String get debugLogFile => '除錯 Log 檔案位置';

  @override
  String get debugViewLog => '檢視／複製 Log';

  @override
  String get debugExportLog => '匯出至下載資料夾';

  @override
  String get debugOpenLog => '開啟 Log 檔';

  @override
  String get debugClearLog => '清除 Log';

  @override
  String get debugLogCopied => '已複製除錯 Log 到剪貼簿';

  @override
  String get debugLogCleared => '已清除除錯 Log';

  @override
  String get debugLogEmpty => '目前尚無除錯紀錄。請先開啟除錯模式後再重試一次解析。';

  @override
  String debugLogExported(String path) {
    return '已匯出 Log 至：$path';
  }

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
  String get errorLoginRequired => '此影音需要登入或年齡驗證，請至「設定」匯入 cookies.txt 後重試。';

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
  String get errorRateLimited =>
      '平台暫時限制了未登入連線的請求次數（HTTP 429）。請於「設定」匯入已登入的 cookies.txt，或稍候／切換網路（代理）後重試。';

  @override
  String get errorBinaryMissing => '找不到下載引擎執行檔（yt-dlp / FFmpeg），請至設定更新引擎。';

  @override
  String errorUnknown(String detail) {
    return '下載失敗：$detail';
  }
}

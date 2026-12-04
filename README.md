# 萬象擷影（OmniFetch）

**萬象擷影（OmniFetch）** 是一款**開源（GNU GPLv3）、全本機執行、免伺服器**的跨平台影音下載應用程式，支援 **Windows、macOS、Linux** 桌面端與 **Android** 原生 App。底層整合 `yt-dlp` 與靜態編譯版 `FFmpeg` / `FFprobe`，支援超過 1,000 個影音平台（YouTube、Bilibili、TikTok、Instagram、X / Twitter、Twitch、SoundCloud、Vimeo 等）。

> 完整圖文操作教學與進階技巧請參閱 **[詳細使用說明書（docs/USER_GUIDE.md）](docs/USER_GUIDE.md)**。

---

## 核心功能一覽

| 類別 | 功能特色 |
| :--- | :--- |
| **跨平台一致體驗** | 單一 Flutter (Material 3) 程式碼庫，支援淺色／深色模式與繁體中文／英文語系；桌面寬螢幕採高密度表格＋雙欄設定，Android 手機自動轉為緊湊資訊卡（免橫向捲動）。 |
| **專業影片串流表** | 完整列出同解析度下的不同編碼（`H.264` / `VP9` / `AV1` / `HEVC`）、FPS、位元率與「影片＋音軌合計預估大小（MB）」，支援「僅相容 H.264」快速篩選與自選搭配音軌。 |
| **純音訊雙模式** | ① **原始音軌直下**：直接下載原始 `Opus` / `AAC` 音軌，免轉檔最快且無二次損耗。<br>② **轉檔輸出**：自選 `MP3` / `M4A` / `FLAC` / `OPUS` 與位元率（`320k` ～ `64k`），依影片長度即時估算輸出檔案大小（MB），自動嵌入封面與標題／作者 Metadata。 |
| **批次與清單下載** | 支援播放清單／頻道解析並自由勾選欲下載項目；另提供「批次多連結模式」，一次貼上多行網址批次排入佇列。 |
| **字幕與片段裁切** | 解析手動與自動字幕語系，支援下載外部 `.srt` 或直接封裝進影片；支援指定起訖時間（如 `01:20` – `03:45`）僅下載精華片段。 |
| **佇列、歷史與日誌** | 支援同時下載數上限（1–5）、暫停／斷點續傳、失敗重試、即時展開 `yt-dlp` 原始執行日誌（Log）；歷史頁支援關鍵字搜尋與「全部／影片／音訊」篩選。 |
| **驗證與代理** | 支援匯入 `cookies.txt` 與設定 HTTP / SOCKS5 Proxy，解鎖需登入、年齡限制或高畫質串流。 |
| **開箱即用與自動更新** | 桌面版內嵌 `yt-dlp` + 靜態 `FFmpeg`/`FFprobe` 並支援 App 內一鍵更新引擎；Android 版內建 `youtubedl-android`、前景服務進度通知與系統「分享」直接喚起下載。 |

---

## 各平台下載與安裝指南

請前往本專案的 **GitHub Releases** 或 **GitHub Actions Artifacts** 下載對應平台的壓縮檔／APK：

### Windows（x64）
1. 下載 `omnifetch-windows-x64.zip` 並解壓縮至任意資料夾（例如 `C:\Apps\OmniFetch`）。
2. 直接雙擊 `omnifetch.exe` 即可使用（已內嵌 `yt-dlp.exe`、`ffmpeg.exe` 與 `ffprobe.exe`）。

### macOS（Apple Silicon / arm64）
1. 下載 `omnifetch-macos.zip` 解壓縮，將 `omnifetch.app` 拖曳至「應用程式（Applications）」資料夾。
2. 由於開源未付費簽章 App 會觸發 macOS Gatekeeper 隔離保護，首次開啟前請打開「終端機（Terminal）」執行一行指令移除隔離標記（同時放行內嵌的 `yt-dlp` 與 `ffmpeg`）：
   ```bash
   xattr -cr /Applications/omnifetch.app
   ```
3. 之後直接雙擊 `omnifetch.app` 即可正常執行。

### Linux（x64）
1. 下載 `omnifetch-linux-x64.tar.gz` 並解壓縮：
   ```bash
   mkdir -p ~/Applications/omnifetch
   tar -xzf omnifetch-linux-x64.tar.gz -C ~/Applications/omnifetch
   ```
2. 直接執行主程式（已內嵌靜態版 `yt-dlp`、`ffmpeg` 與 `ffprobe`，不依賴系統 FFmpeg 版本）：
   ```bash
   ~/Applications/omnifetch/omnifetch
   ```

### Android（Android 7.0 / API 24 以上）
1. 下載 `android-apks` 壓縮檔，建議依手機架構選擇：
   - **現代多數 Android 手機（推薦）**：安裝 `app-arm64-v8a-release.apk`（體積較小）。
   - **舊款 32 位元手機**：安裝 `app-armeabi-v7a-release.apk`。
   - **不確定架構**：安裝通用版 `app-release.apk`。
2. 首次開啟時若跳出通知權限提示，建議允許通知以在背景下載時於通知列即時查看進度。
3. 可直接在 YouTube、TikTok、瀏覽器中點擊「**分享 → OmniFetch**」自動帶入連結解析。

---

## 專案架構

```text
lib/
├── main.dart / app.dart               # App 進入點、Material 3 主題與多語系設定
├── l10n/                              # ARB 多語系資源（繁體中文 zh_TW / 英文 en）
├── data/
│   ├── models/media_info.dart         # 串流編碼解析、字幕解析、音訊 MB 估算與請求模型
│   ├── models/download_task.dart      # 任務狀態機與即時 Log 環形緩衝
│   ├── database/app_database.dart     # Drift (SQLite) 持久化任務與設定
│   └── error_mapper.dart              # yt-dlp stderr 錯誤轉譯為友善提示
├── engine/
│   ├── downloader_engine.dart         # 跨平台下載引擎抽象介面
│   ├── ytdlp_args_builder.dart        # 統一 CLI 參數組裝與結構化進度解析
│   ├── desktop_binary_manager.dart    # 桌面端執行檔同步與 yt-dlp 線上更新
│   ├── desktop_ytdlp_engine.dart      # Win/Mac/Linux 子行程實作
│   └── android_ytdlp_engine.dart      # Android MethodChannel / EventChannel 橋接
├── state/                             # Riverpod 狀態、佇列排程、設定、更新與分享監聽
└── ui/
    ├── widgets/stream_table.dart      # 自適應高密度串流表（桌面表格／手機資訊卡）
    └── screens/                       # 下載頁、佇列頁、歷史頁、設定頁與響應式外殼
android/app/src/main/kotlin/.../
├── MainActivity.kt                    # 平台通道註冊與 ACTION_SEND 分享接收
├── EngineChannelHandler.kt            # youtubedl-android 呼叫與線上更新
└── DownloadForegroundService.kt       # Android 前景下載服務與 MediaScanner 媒體庫掃描
```

---

## 本機開發與建置

### 環境需求
- Flutter SDK（Stable 3.x）與 Dart SDK
- Linux 桌面建置需安裝：`sudo apt-get install -y libgtk-3-dev ninja-build clang pkg-config liblzma-dev`
- Android 建置需安裝 Java 17 與 Android SDK（API 35）

### 常用指令

```bash
# 安裝依賴與產生程式碼
flutter pub get
flutter gen-l10n
dart run build_runner build

# 靜態分析與測試
flutter analyze
flutter test

# 建置各平台
flutter build linux --release
flutter build windows --release
flutter build macos --release
flutter build apk --release --split-per-abi
```

### 自動化發佈（GitHub Actions）
專案內建 [`.github/workflows/release.yml`](.github/workflows/release.yml)：
- 手動於 GitHub **Actions → Release Cross-Platform Builds → Run workflow** 即可建置四平台產物。
- 推送版本標籤（例如 `git tag v2.0.0 && git push origin v2.0.0`）會自動建置並建立 GitHub Release。

---

## 授權與免責聲明

本專案採用 **[GNU General Public License v3.0](LICENSE)** 開源授權（相容 `youtubedl-android` 與 GPL 建置版 `FFmpeg`）。

> [!NOTE]
> 本工具僅供下載公開可存取或您擁有合法使用權限的影音內容，**不支援亦不提供**破解任何 DRM 數位版權管理或付費加密串流的功能。使用時請遵守各平台服務條款與當地著作權法規。

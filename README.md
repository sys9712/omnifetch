# OmniFetch

開源（GNU GPLv3）、全本機執行、免伺服器的跨平台影音下載應用程式，支援 **Windows / macOS / Linux** 桌面端與 **Android** 原生 App。

## 核心特色

- **跨平台單一程式碼庫**：以 Flutter (Material 3) 建構響應式介面，支援淺色／深色主題與繁體中文／英文語系。
- **本機引擎驅動**：
  - 桌面端內嵌並支援一鍵更新 `yt-dlp` 與 `FFmpeg`。
  - Android 端整合 `youtubedl-android` 與前景服務（Foreground Service），支援系統「分享」直接喚起下載與背景進度通知。
- **完整 MVP 功能**：
  - 單一影片下載（可選畫質與 MP4 / MKV / WEBM 容器）
  - 純音訊提取（MP3 / M4A / FLAC / OPUS，自動嵌入封面與標題／作者 Metadata）
  - 播放清單／頻道批次解析與勾選下載
  - 多工佇列（暫停／續傳／重試／取消）、下載歷史紀錄與剪貼簿連結偵測

## 本機開發與驗證

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter analyze
flutter test
```

### 建置目標平台

```bash
# Android APK
flutter build apk --debug

# Linux Desktop (Ubuntu/Debian 需先安裝 libgtk-3-dev)
flutter build linux --debug
```

## 授權與免責聲明

本專案採用 [GNU General Public License v3.0](LICENSE) 開源授權。本工具僅供下載公開可存取或您擁有合法權限的影音內容，不支援破解 DRM 保護串流。

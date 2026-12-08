# 萬象流影（OmniFetch）Design System 規範

本文件定義 **萬象流影（OmniFetch）** 跨平台（Windows / macOS / Linux + Android）的統一設計語言、色彩語意 Token、字體與數據對齊規範、響應式斷點與核心元件基準，程式碼對應實作集中於 `lib/ui/theme/app_tokens.dart` 與 `lib/app.dart`。

---

## 1. 設計原則
1. **資訊高密度但不擁擠**：桌面端採對齊表格與雙欄工作區，所有技術數據（ID、位元率、MB、速率、ETA、版本號）強制使用等寬字體（`monospace`）。
2. **行動端零橫向溢出**：於窄螢幕（360px 起）自動降級為上下堆疊或緊湊雙行資訊卡。
3. **平面細邊框層次**：全站卡片統一透過 `CardThemeData` 採用 `elevation: 0`、`surfaceContainerLow` 與 `1px outlineVariant` 細邊框，圓角即時跟隨所選 `GuiStyle`。
4. **安全邊界與明確回饋**：首次啟動強制完成 `yt-dlp` 下載驗證才開啟主介面；錯誤一律轉譯為友善語意，並提供可展開終端 Log。

---

## 2. 五大 GUI 風格矩陣（`GuiStyle`）

| 風格代號 | 名稱 | Seed Color | 卡片圓角 (`r`) | 控制項圓角 (`0.8r`) | 視覺密度 |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `proBlue`（預設） | 專業深藍 | `#2563EB` | `10px` | `8px` | `compact` |
| `emerald` | 翡翠極簡 | `#059669` | `16px` | `12.8px` | `standard` |
| `amberStudio` | 暖金工坊 | `#D97706` | `12px` | `9.6px` | `standard` |
| `auroraViolet` | 極光紫韻 | `#7C3AED` | `14px` | `11.2px` | `standard` |
| `monochrome` | 極簡純粹 | `#475569`（自訂灰階） | `6px` | `4.8px` | `compact` |

---

## 3. 語意編碼徽章色票（`OmniSemanticColors.codecColors`）

| 編碼 | 淺色背景 / 文字 | 深色背景 / 文字 |
| :--- | :--- | :--- |
| **H.264** | `#DBEAFE` / `#1D4ED8` | `#1E3A5F` / `#93C5FD` |
| **VP9** | `#EDE9FE` / `#6D28D9` | `#3B1F5E` / `#C4B5FD` |
| **AV1** | `#DCFCE7` / `#15803D` | `#14422B` / `#86EFAC` |
| **HEVC** | `#FFEDD5` / `#C2410C` | `#4A2511` / `#FDBA74` |
| **Opus** | `#CCFBF1` / `#0F766E` | `#134E4A` / `#5EEAD4` |
| **AAC** | `#FEF3C7` / `#B45309` | `#4C2B08` / `#FCD34D` |

終端日誌（Log Console）色票：`terminalBg = #0F172A`、`terminalFg = #94A3B8`。

---

## 4. 間距、斷點與最大寬度（`app_tokens.dart`）

- **間距尺（`AppSpacing`）**：`xs = 4`、`sm = 8`、`md = 12`、`lg = 16`、`xl = 24`。
- **斷點（`AppBreakpoints`）**：
  - `streamTable = 500px`（`StreamTable` 表格／雙行卡切換）
  - `compactSettings = 560px`（設定頁上下堆疊／左右並排切換）
  - `navigationRail = 720px`（底部 `NavigationBar`／左側 `NavigationRail` 切換）
  - `twoColumnWorkspace = 900px`（下載頁單欄／雙欄工作區切換）
- **最大容器寬度（`AppMaxWidths`）**：`gateCard = 440px`、`settings = 760px`、`workspace = 1120px`。

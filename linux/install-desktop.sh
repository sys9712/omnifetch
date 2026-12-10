#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_ID="com.omnifetch.omnifetch"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DESKTOP_DIR="$DATA_HOME/applications"
ICON_DIR="$DATA_HOME/icons/hicolor/256x256/apps"
mkdir -p "$DESKTOP_DIR" "$ICON_DIR"

ICON_SRC="$APP_DIR/app_icon.png"
if [ ! -f "$ICON_SRC" ] && [ -f "$APP_DIR/data/flutter_assets/assets/app_icon.png" ]; then
  ICON_SRC="$APP_DIR/data/flutter_assets/assets/app_icon.png"
fi

ICON_DEST="$ICON_DIR/$APP_ID.png"
if [ -f "$ICON_SRC" ]; then
  cp "$ICON_SRC" "$ICON_DEST"
fi

# Remove legacy desktop entry if present.
rm -f "$DESKTOP_DIR/omnifetch.desktop" "$HOME/Desktop/omnifetch.desktop"

DESKTOP_FILE="$DESKTOP_DIR/$APP_ID.desktop"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=OmniFetch
Name[zh_TW]=萬象流影
Name[zh_CN]=萬象流影
Comment=Cross-platform video & audio downloader
Comment[zh_TW]=跨平台影音下載工具
Exec="$APP_DIR/omnifetch"
Icon=$ICON_DEST
Terminal=false
Categories=AudioVideo;Network;Utility;
StartupWMClass=$APP_ID
EOF

chmod +x "$DESKTOP_FILE"
if [ -d "$HOME/Desktop" ]; then
  cp "$DESKTOP_FILE" "$HOME/Desktop/$APP_ID.desktop"
  chmod +x "$HOME/Desktop/$APP_ID.desktop"
fi

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DESKTOP_DIR" || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "$DATA_HOME/icons/hicolor" || true

echo "已建立桌面與應用程式選單捷徑（萬象流影 -> $APP_DIR/omnifetch）"

#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$DESKTOP_DIR"

DESKTOP_FILE="$DESKTOP_DIR/omnifetch.desktop"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=OmniFetch
Name[zh_TW]=萬象流影
Name[zh_CN]=萬象流影
Comment=Cross-platform video & audio downloader
Comment[zh_TW]=跨平台影音下載工具
Exec="$APP_DIR/omnifetch"
Icon=$APP_DIR/app_icon.png
Terminal=false
Categories=AudioVideo;Network;Utility;
StartupWMClass=omnifetch
EOF

chmod +x "$DESKTOP_FILE"
if [ -d "$HOME/Desktop" ]; then
  cp "$DESKTOP_FILE" "$HOME/Desktop/omnifetch.desktop"
  chmod +x "$HOME/Desktop/omnifetch.desktop"
fi
echo "已建立桌面與應用程式選單捷徑（萬象流影 -> $APP_DIR/omnifetch）"

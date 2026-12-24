#!/usr/bin/env bash
set -euo pipefail

if ! command -v xprop >/dev/null 2>&1; then
    echo "Error: xprop is not installed. Run: sudo pacman -S xorg-xprop"
    exit 1
fi

TARGET="${1:-scipnet-mail}"
DESKTOP_FILE="/usr/share/applications/${TARGET}.desktop"
if [[ ! -f "$DESKTOP_FILE" ]]; then
    echo "Usage: $0 [scipnet-mail|scip-database]"
    exit 1
fi

echo "==> Click the $TARGET window when your cursor turns into a '+'..."
WM="$(xprop WM_CLASS | awk -F'"' '{print $2}')"
sudo sed -i "s|^StartupWMClass=.*|StartupWMClass=$WM|" "$DESKTOP_FILE"
sudo update-desktop-database /usr/share/applications 2>/dev/null || true
kbuildsycoca6 2>/dev/null || kbuildsycoca5 2>/dev/null || true
echo "[OK] Updated StartupWMClass=$WM in $DESKTOP_FILE. Reopen the app."
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
MAIL_DIR="/usr/share/scipnet-mail"

echo "==> [Module 4] Installing SCiPnet Mail, SCiPnet Database & Desktop Assignments..."

sudo mkdir -p "$MAIL_DIR"
sudo cp "$SCRIPT_DIR/scipnet-mail/src/index.html" "$MAIL_DIR/index.html"

if [[ -f "/usr/share/lightdm-webkit/themes/scp/scp-logo.webp" ]]; then
    sudo cp /usr/share/lightdm-webkit/themes/scp/scp-logo.webp "$MAIL_DIR/scp-logo.webp"
    sudo python3 "$ROOT_DIR/scripts/generate-icon.py" "$MAIL_DIR/scp-logo.webp" "$MAIL_DIR/scp-icon.png" || \
        sudo cp "$ROOT_DIR/assets/scp-icon-fallback.png" "$MAIL_DIR/scp-icon.png"
else
    sudo cp "$ROOT_DIR/assets/scp-icon-fallback.png" "$MAIL_DIR/scp-icon.png"
fi
sudo chmod -R a+rX "$MAIL_DIR"

sudo cp "$SCRIPT_DIR/scipnet-mail/desktop/scipnet-mail.desktop" /usr/share/applications/
sudo cp "$SCRIPT_DIR/scip-database/scip-database.desktop" /usr/share/applications/
sudo chmod a+r /usr/share/applications/scipnet-mail.desktop /usr/share/applications/scip-database.desktop

# Install read-only Assignments.txt onto the user's Desktop
mkdir -p "$HOME/Desktop"
sudo cp "$SCRIPT_DIR/assignment-update/Assignments.txt" "$HOME/Desktop/Assignments.txt"
sudo chown root:root "$HOME/Desktop/Assignments.txt"
sudo chmod 444 "$HOME/Desktop/Assignments.txt"

sudo update-desktop-database /usr/share/applications 2>/dev/null || true
kbuildsycoca6 2>/dev/null || kbuildsycoca5 2>/dev/null || true


WALL_DIR="/usr/share/wallpapers/scip-os"
sudo mkdir -p "$WALL_DIR"
if [[ -f "$SCRIPT_DIR/wallpaper/Garage.png" ]]; then
    sudo cp "$SCRIPT_DIR/wallpaper/Garage.png" "$WALL_DIR/Garage.png"
elif [[ -f "$SCRIPT_DIR/wallpaper/Garage.jpg" ]]; then
    sudo cp "$SCRIPT_DIR/wallpaper/Garage.jpg" "$WALL_DIR/Garage.jpg"
fi
sudo chmod -R a+rX "$WALL_DIR"

sudo install -m 755 "$SCRIPT_DIR/wallpaper/set-wallpaper.sh" /usr/local/bin/scp-set-wallpaper.sh
sudo cp "$SCRIPT_DIR/wallpaper/scip-wallpaper.desktop" /etc/xdg/autostart/scip-wallpaper.desktop
sudo chmod a+r /etc/xdg/autostart/scip-wallpaper.desktop

# Apply immediately (only in session)
if [[ -n "${DISPLAY:-}" ]] && command -v plasma-apply-wallpaperimage >/dev/null 2>&1; then
    /usr/local/bin/scp-set-wallpaper.sh &
fi

echo "[OK] Module 4 (Desktop Apps) complete."
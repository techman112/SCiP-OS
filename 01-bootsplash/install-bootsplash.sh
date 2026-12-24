#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="/usr/share/plymouth/themes/scp-os"

echo "==> Installing SCiP OS Plymouth Bootsplash..."

sudo mkdir -p "$THEME_DIR"
sudo cp "$SCRIPT_DIR/plymouth/scp-os/scp-os.plymouth" "$THEME_DIR/"
sudo cp "$SCRIPT_DIR/plymouth/scp-os/scp-os.script" "$THEME_DIR/"

# Copy logo
if [[ -f "$SCRIPT_DIR/assets/scp-logo.png" ]]; then
    sudo cp "$SCRIPT_DIR/assets/scp-logo.png" "$THEME_DIR/scp-logo.png"
else
    echo "[!] Missing assets/scp-logo.png — add your SCP logo before rebuilding initramfs."
    exit 1
fi

# Progress bar that I am not sure works 100% lol
sudo python3 - << 'PYEOF'
from PIL import Image
Image.new("RGBA", (320, 4), (44, 50, 60, 255)).save("/usr/share/plymouth/themes/scp-os/progress-track.png")
Image.new("RGBA", (320, 4), (214, 156, 62, 255)).save("/usr/share/plymouth/themes/scp-os/progress-fill.png")
PYEOF

# Install audio service (make sure the file exists or it will be skipped.....)
if [[ -f "$SCRIPT_DIR/assets/boot-music.mp3" ]]; then
    echo "==> Installing early boot audio service..."
    sudo cp "$SCRIPT_DIR/assets/boot-music.mp3" "$THEME_DIR/boot-music.mp3"
    sudo cp "$SCRIPT_DIR/systemd/scp-boot-music.service" /etc/systemd/system/scp-boot-music.service
    sudo systemctl daemon-reload
    sudo systemctl enable scp-boot-music.service
else
    echo "[i] Skipping boot audio (no assets/boot-music.mp3 found)."
fi

# Setting
echo "==> Applying Plymouth theme..."
sudo plymouth-set-default-theme scp-os

if command -v dracut-rebuild >/dev/null 2>&1; then
    echo "==> Rebuilding initramfs with dracut-rebuild (EndeavourOS)..."
    sudo dracut-rebuild
elif command -v mkinitcpio >/dev/null 2>&1; then
    echo "==> Rebuilding initramfs with mkinitcpio (Arch)..."
    sudo mkinitcpio -P
else
    echo "[!] Neither dracut-rebuild nor mkinitcpio found. Rebuild your initramfs manually."
fi

echo "[OK] SCiP OS Bootsplash installed. Ensure 'quiet splash' is set in your kernel parameters."
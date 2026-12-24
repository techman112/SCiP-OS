#!/usr/bin/env bash
set -euo pipefail

echo "==> Uninstalling SCiP OS components..."
sudo systemctl disable scp-boot-music.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/scp-boot-music.service
sudo systemctl daemon-reload

sudo rm -rf /usr/share/plymouth/themes/scp-os
sudo rm -rf /usr/share/lightdm-webkit/themes/scp
sudo rm -f /usr/local/bin/scp-breach.py /usr/local/bin/scp-notify-assignment
sudo rm -rf /usr/share/scp-breach /usr/share/scipnet-mail
sudo rm -f /usr/share/applications/scipnet-mail.desktop /usr/share/applications/scip-database.desktop
sudo rm -rf /usr/share/wallpapers/scip-os
sudo rm -f /usr/local/bin/scp-set-wallpaper.sh /etc/xdg/autostart/scip-wallpaper.desktop
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/scp-breach.desktop"

sudo update-desktop-database /usr/share/applications 2>/dev/null || true
kbuildsycoca6 2>/dev/null || kbuildsycoca5 2>/dev/null || true
echo "[OK] SCiP OS uninstalled."
echo "Sorry to see you go! If you had any issues, feel free to make an issue report on the repository."
echo "Created by Techman112"

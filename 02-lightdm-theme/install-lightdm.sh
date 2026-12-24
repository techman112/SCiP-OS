#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="/usr/share/lightdm-webkit/themes/scp"

echo "==> Installing SCiP OS LightDM WebKit2 Theme..."

sudo mkdir -p "$THEME_DIR"
sudo cp "$SCRIPT_DIR/theme/index.theme" "$THEME_DIR/"
sudo cp "$SCRIPT_DIR/theme/index.html" "$THEME_DIR/"

if [[ -f "$SCRIPT_DIR/assets/scp-logo.webp" ]]; then
    sudo cp "$SCRIPT_DIR/assets/scp-logo.webp" "$THEME_DIR/scp-logo.webp"
else
    echo "[!] Missing assets/scp-logo.webp — copy your SCP logo into $THEME_DIR/scp-logo.webp."
fi

sudo chmod -R a+rX "$THEME_DIR"

echo "==> Configuring LightDM to use lightdm-webkit2-greeter (theme: scp)..."
sudo sed -i 's/^#\?greeter-session=.*/greeter-session=lightdm-webkit2-greeter/' /etc/lightdm/lightdm.conf
sudo sed -i 's/^#\?webkit_theme\s*=.*/webkit_theme        = scp/' /etc/lightdm/lightdm-webkit2-greeter.conf

echo "==> Disabling Linux built-in pam_faillock (deny = 0)..."
sudo sed -i 's/^#\?\s*deny\s*=.*/deny = 0/' /etc/security/faillock.conf
grep -q '^deny = 0' /etc/security/faillock.conf || echo 'deny = 0' | sudo tee -a /etc/security/faillock.conf > /dev/null

echo "[OK] LightDM SCP theme installed. Test with: dm-tool switch-to-greeter"
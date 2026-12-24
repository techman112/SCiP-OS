#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing SCiP OS Containment Breach Overlay..."

sudo install -m 755 "$SCRIPT_DIR/bin/scp-breach.py" /usr/local/bin/scp-breach.py
sudo mkdir -p /usr/share/scp-breach

if [[ -f "$SCRIPT_DIR/assets/breach-alarm.mp3" ]]; then
    sudo cp "$SCRIPT_DIR/assets/breach-alarm.mp3" /usr/share/scp-breach/breach-alarm.mp3
    sudo chmod a+r /usr/share/scp-breach/breach-alarm.mp3
else
    echo "[i] No assets/breach-alarm.mp3 found — overlay will run silently until audio is added."
fi

# Makes shortcut (Ctrl+Alt+Shift+B)
DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
mkdir -p "$DESKTOP_DIR"
cat << 'EOF' > "$DESKTOP_DIR/scp-breach.desktop"
[Desktop Entry]
Type=Application
Name=SCiP Containment Breach
Exec=/usr/local/bin/scp-breach.py
NoDisplay=true
EOF

if command -v kwriteconfig6 >/dev/null 2>&1; then
    KWRITE="kwriteconfig6"
elif command -v kwriteconfig5 >/dev/null 2>&1; then
    KWRITE="kwriteconfig5"
else
    KWRITE=""
fi

if [[ -n "$KWRITE" ]]; then
    "$KWRITE" --file kglobalshortcutsrc --group "scp-breach.desktop" --key "_k_friendly_name" "SCiP Containment Breach"
    "$KWRITE" --file kglobalshortcutsrc --group "scp-breach.desktop" --key "_launch" "Ctrl+Alt+Shift+B,none,SCiP Containment Breach"
    echo "==> Bound Ctrl+Alt+Shift+B in KDE Plasma (log out and back in if shortcut doesn't trigger immediately)."
else
    echo "[i] KDE kwriteconfig not found — bind Ctrl+Alt+Shift+B to /usr/local/bin/scp-breach.py manually."
fi

echo "[OK] Containment Breach Overlay installed."
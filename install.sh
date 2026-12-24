#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================================"
echo "  SCiP OS — Site-02 Full Workstation Installer"
echo "========================================================"

"$ROOT_DIR/01-bootsplash/install-bootsplash.sh"
"$ROOT_DIR/02-lightdm-theme/install-lightdm.sh"
"$ROOT_DIR/03-containment-breach/install-breach.sh"
"$ROOT_DIR/04-desktop-apps/install-desktop-apps.sh"

echo ""
echo "========================================================"
echo "  [OK] SCiP OS installation complete!"
echo "  - Reboot to test Plymouth bootsplash & LightDM theme"
echo "  - Press Ctrl+Alt+Shift+B to trigger Containment Breach"
echo "  - Open SCiPnet Mail / SCiPnet Database from App Menu"
echo "  - Check ~/Documents/Assignments.txt for new research assignments"
echo "  - Thanks for using SCiP OS! If you get any issues, please make a issue report on the repository."
echo "  - Created by Techman112
echo "========================================================"
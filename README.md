<p align="center">
  <img src="assets/Readme_banner.jpeg" alt="SCiP Foundation Terminal — Created by techman112" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/OS-EndeavourOS%20%2F%20Arch%20Linux-1793d1?style=flat-square" alt="EndeavourOS / Arch Linux">
  <img src="https://img.shields.io/badge/Desktop-KDE%20Plasma%20(Xorg)-1d99f3?style=flat-square" alt="KDE Plasma Xorg">
  <img src="https://img.shields.io/badge/Site-Site--02%20%5BTERMINAL%20B6%5D-c4882b?style=flat-square" alt="Site-02">
  <img src="https://img.shields.io/badge/License-MIT%20%2F%20CC%20BY--SA%203.0-2c333e?style=flat-square" alt="License">
</p>

A modular SCP Foundation workstation transformation for **EndeavourOS / Arch Linux (KDE Plasma + Xorg)**. Turns a standard Linux install into a functional **Site-02** terminal complete with a custom bootsplash, 3-strike login lockout, full-screen containment breach overlay, and an offline intranet mail client. This branch (main) is meant for the game SCP:SL, the template branch will contain a more "blank" version of SCiP.

**TO INSTALL THIS, YOU WILL NEED TO HAVE ENDEAVOUROS OR ARCH LINUX ALREADY INSTALLED! THIS DOES NOT CONTAIN ANY FILES FOR OS INSTALLATION.**


---

## Modules

| Module | Directory | Description |
| :--- | :--- | :--- |
| **01 — Bootsplash** | `01-bootsplash/` | Custom Plymouth theme (`scp-os`) with fade-in logo, progress bar, and optional early boot audio via `scp-boot-music.service`. |
| **02 — Login Screen** | `02-lightdm-theme/` | LightDM WebKit2 greeter (`scp`) with a 3-strike **Terminal Lockout** overlay, scrolling hazard bars, `\` admin override, and `pam_faillock` disabled (`deny = 0`). |
| **03 — Breach Overlay** | `03-containment-breach/` | Full-screen PyQt6 emergency lockdown screen (`scp-breach.py`) with 60 FPS hazard bars, looping klaxon audio, and `O5-OVERRIDE` clearance code. |
| **04 — Desktop Apps** | `04-desktop-apps/` | **SCiPnet Mail v5.4**, **SCiPnet Database** (isolated SCP Wiki app), and read-only `~/Desktop/Assignments.txt`. |

---

## Step-by-Step Installation (EndeavourOS / Arch Linux — KDE Plasma + Xorg)

1. **Install required dependencies**  
   Open a terminal and install the needed packages:
   ```bash
   sudo pacman -S --needed unzip chromium mpv plymouth python-pyqt6 python-pillow xorg-xprop lightdm lightdm-webkit2-greeter
   ```

2. **Switch your display manager to LightDM (if using SDDM)**
   ```bash
   sudo systemctl disable sddm 2>/dev/null || true
   sudo systemctl enable lightdm
   ```

3. **Clone the repository (or extract the release ZIP)**
   ```bash
   git clone https://github.com/techman112/scip-os.git
   cd scip-os
   ```
   *(If using the downloadable ZIP instead: `unzip scip-os-main.zip && cd scip-os`)*

4. **(Optional) Add your custom logo and audio files**  
   A white-on-transparent SCP fallback emblem is already bundled (`assets/scp-icon-fallback.png`), so this step is optional. If you want your own audio or logo installed automatically, place them here before installing:
   * `01-bootsplash/assets/scp-logo.png` and `01-bootsplash/assets/boot-music.mp3`
   * `02-lightdm-theme/assets/scp-logo.webp`
   * `03-containment-breach/assets/breach-alarm.mp3`

5. **Make the scripts executable and run the master installer**
   ```bash
   chmod +x install.sh uninstall.sh scripts/* \
     01-bootsplash/install-bootsplash.sh \
     02-lightdm-theme/install-lightdm.sh \
     03-containment-breach/install-breach.sh 03-containment-breach/bin/scp-breach.py \
     04-desktop-apps/install-desktop-apps.sh

   ./install.sh
   ```

6. **Verify `quiet splash` kernel parameters (for Plymouth bootsplash)**
   * **systemd-boot (default on EndeavourOS):** Ensure `quiet splash` is in `/etc/kernel/cmdline`, then run `sudo reinstall-kernels`.
   * **GRUB:** Ensure `quiet splash` is inside `GRUB_CMDLINE_LINUX_DEFAULT` in `/etc/default/grub`, then run `sudo grub-mkconfig -o /boot/grub/grub.cfg`.

7. **Reboot**
   ```bash
   sudo reboot
   ```

---

## Post-Install Verification

* **Bootsplash:** The dark `scp-os` Plymouth screen and progress bar appear during startup (with early boot music if `boot-music.mp3` was added).
* **Login Screen:** The Site-02 LightDM greeter loads. Entering 3 wrong passwords triggers the **Terminal Lockout** overlay; press `\` to clear it.
* **Containment Breach Overlay:** Once logged into KDE Plasma, press `Ctrl` + `Alt` + `Shift` + `B` to launch the full-screen breach overlay. Type `O5-OVERRIDE` and press `Enter` to dismiss it.
* **Desktop Apps & Assignments:** Open **SCiPnet Mail** and **SCiPnet Database** from the Application Launcher, and verify `~/Desktop/Assignments.txt` is present and read-only.

---

## Controls & Overrides

| Action | Key / Passcode |
| :--- | :--- |
| Trigger Containment Breach Overlay | `Ctrl` + `Alt` + `Shift` + `B` |
| Clear Containment Breach Overlay | `O5-OVERRIDE` + `Enter` |
| Clear LightDM 3-Strike Terminal Lockout | `\` (Backslash) |

---

## Troubleshooting

**KDE shows the default Chromium icon on the taskbar:**  
Keep **SCiPnet Mail** or **SCiPnet Database** open, run the helper script, and click the app window when the crosshair appears:

```bash
./scripts/fix-taskbar-icon.sh scipnet-mail
# or
./scripts/fix-taskbar-icon.sh scip-database
```

**Reset SCiPnet Mail back to default emails:**
```bash
rm -rf ~/.config/scipnet-mail
```

---

## Uninstall

```bash
./uninstall.sh
```

---

## License & Attribution

* Source code and installation scripts are released under the **MIT License** (`LICENSE`).
* SCP Foundation lore, terminology, and emblems are derived from the SCP Wiki and SCP:SL canon under **CC BY-SA 3.0**.
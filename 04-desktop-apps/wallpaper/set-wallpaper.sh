WALLPAPER="/usr/share/wallpapers/scip-os/Garage.png"
[[ -f "$WALLPAPER" ]] || WALLPAPER="/usr/share/wallpapers/scip-os/Garage.jpg"
[[ -f "$WALLPAPER" ]] || exit 0

# Wait for plasma to do it's thing (15 seconds max) and set wallpaper
for _ in $(seq 1 15); do
    if pgrep -x plasmashell >/dev/null 2>&1; then
        sleep 2
        plasma-apply-wallpaperimage "$WALLPAPER" >/dev/null 2>&1
        exit 0
    fi
    sleep 1
done
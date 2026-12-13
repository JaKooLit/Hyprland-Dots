#!/usr/bin/env bash
# Apply the installed wallpaper and GTK preferences once the session is ready.

set -euo pipefail

hypr_dir="$HOME/.config/hypr"
marker="$hypr_dir/.initial_startup_done"
wallpaper="$hypr_dir/wallpaper_effects/.wallpaper_current"

[[ ! -f "$marker" ]] || exit 0
if [[ ! -s "$wallpaper" ]]; then
    printf '[ERROR] First login wallpaper is missing at %s\n' "$wallpaper" >&2
    exit 1
fi

# Startup_Apps.lua starts the daemon. Wait for its IPC socket before using it.
for ((attempt = 0; attempt < 20; attempt++)); do
    if awww query >/dev/null 2>&1; then
        break
    fi
    sleep 0.25
done
if (( attempt == 20 )); then
    printf '[ERROR] awww-daemon did not become ready for the first login.\n' >&2
    exit 1
fi

# copy.sh has already generated the Wallust templates from this image.
awww img "$wallpaper" --transition-bezier .43,1.19,1,.4 --transition-fps 30 \
    --transition-type grow --transition-pos 0.925,0.977 --transition-duration 2

apply_theme_if_installed() {
    local setting="$1" theme="$2"
    shift 2
    local directory
    for directory in "$@"; do
        if [[ -d "$directory/$theme" ]]; then
            gsettings set org.gnome.desktop.interface "$setting" "$theme"
            return
        fi
    done
}

if command -v gsettings >/dev/null 2>&1 &&
    gsettings list-schemas | grep -Fx org.gnome.desktop.interface >/dev/null; then
    local_data="${XDG_DATA_HOME:-$HOME/.local/share}"
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark
    apply_theme_if_installed gtk-theme Flat-Remix-GTK-Blue-Dark \
        "$HOME/.themes" "$local_data/themes" /usr/local/share/themes /usr/share/themes
    apply_theme_if_installed icon-theme Flat-Remix-Blue-Dark \
        "$HOME/.icons" "$local_data/icons" /usr/local/share/icons /usr/share/icons
fi

touch -- "$marker"

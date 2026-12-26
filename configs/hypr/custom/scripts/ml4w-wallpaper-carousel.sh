#!/usr/bin/env bash
set -euo pipefail

if qs -c ml4w-wallpaper ipc call wallpaper-carousel toggle >/dev/null 2>&1; then
    exit 0
fi

# Ensure Qt module env matches Hyprland session when run outside a reload
export ML4W_WALLPAPER_OPEN_ON_START=1
exec qs -c ml4w-wallpaper

#!/usr/bin/env bash
set -euo pipefail

printf '== Hyprland config ==\n'
hyprland --verify-config 2>&1 | tail -n 5

printf '\n== Python runtime ==\n'
"$HOME/.local/state/quickshell/.venv/bin/python" -c \
  'import gi, cairo, dbus, numpy, cv2, pywayland; print("end4 Python imports ok")'

printf '\n== User services ==\n'
printf 'ydotool enabled=%s active=%s\n' \
  "$(systemctl --user is-enabled ydotool.service 2>/dev/null || true)" \
  "$(systemctl --user is-active ydotool.service 2>/dev/null || true)"
printf 'swaync enabled=%s active=%s\n' \
  "$(systemctl --user is-enabled swaync.service 2>/dev/null || true)" \
  "$(systemctl --user is-active swaync.service 2>/dev/null || true)"

printf '\n== Required commands ==\n'
for c in qs fuzzel dolphin cava wlogout swappy wf-recorder wtype ydotool hyprshot trans fish starship matugen secret-tool blueman-manager nm-connection-editor; do
  command -v "$c" >/dev/null && printf 'yes %s\n' "$c" || printf 'NO  %s\n' "$c"
done

printf '\n== Fonts ==\n'
for f in 'Google Sans Flex' 'Rubik' 'Readex Pro' 'Space Grotesk' 'Material Symbols Rounded' 'Material Symbols Outlined'; do
  printf '%s -> %s\n' "$f" "$(fc-match -f '%{family}\n' "$f")"
done

printf '\n== sidebar.cornerOpen ==\n'
jq '.sidebar.cornerOpen' "$HOME/.config/illogical-impulse/config.json"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || hyprctl instances >/dev/null 2>&1; then
  printf '\n== Live Hyprland ==\n'
  hyprctl configerrors
  hyprctl -j layers | jq '[.[] | .levels[][] | select(.namespace | startswith("quickshell") or .namespace == "ml4w-wallpaper-carousel")] | map(.namespace)'
  hyprctl binds -j | jq -r '.[] | select(.key == "W" or .key == "T") | "\(.modmask)\t\(.key)\t\(.description)"'
fi

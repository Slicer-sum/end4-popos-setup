# end4 (`end-4/dots-hyprland`) on Pop!_OS 26.04 LTS

Reproducible setup guide, exact commands, compatibility patches, and custom desktop tweaks for running [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (Quickshell) on Pop!_OS 26.04 LTS (`resolute`).

## Tested environment

| Component | Version / Ref |
| --- | --- |
| OS | Pop!_OS 26.04 LTS (`resolute`, `ID=pop`, `ID_LIKE="ubuntu debian"`) |
| Hyprland | `0.57.2` (commit `11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947`, Lua config) |
| Quickshell | `0.3.2` |
| end4 dotfiles | `https://github.com/end-4/dots-hyprland.git` @ `cbd6bd02f80547431d0e68b095f1d3ae4aeab201` |
| Python tooling | `uv 0.14.0`, Python `3.12.16` |

## Why Pop!_OS needs manual steps

`end-4/dots-hyprland`'s `./setup` script classifies Pop!_OS as an unsupported `fallback` distro and forces its experimental `--via-nix` path. This guide skips Nix, installs the dotfiles with `./setup install-files`, installs runtime dependencies from Pop!_OS/Ubuntu repositories (plus user-local extracts where needed), and applies minimal Pop!_OS compatibility patches.

## Repository layout

- [README.md](README.md) — full step-by-step guide, commands, verification, and rollback
- [requirements-frozen.txt](requirements-frozen.txt) — 33 pinned Python packages installed in `~/.local/state/quickshell/.venv`
- [patches/env.lua.diff](patches/env.lua.diff) — adds deduplicated user-local Qt paths to Hyprland's `env.lua`
- [patches/Config.qml.diff](patches/Config.qml.diff) — maps Bluetooth and network actions to `blueman-manager` and `nm-connection-editor`
- [patches/WTextField.qml.diff](patches/WTextField.qml.diff) — removes unavailable `QtQuick.Controls.FluentWinUI3` import
- [configs/hypr/hyprland/env.lua](configs/hypr/hyprland/env.lua) — patched Hyprland environment file
- [configs/hypr/custom/rules.lua](configs/hypr/custom/rules.lua) — default floating windows rule
- [configs/hypr/custom/keybinds.lua](configs/hypr/custom/keybinds.lua) — binds `SUPER + W` to the ML4W wallpaper carousel (unbinding browser on `SUPER + W` and old `CTRL + SUPER + T`)
- [configs/hypr/custom/scripts/ml4w-wallpaper-carousel.sh](configs/hypr/custom/scripts/ml4w-wallpaper-carousel.sh) — IPC toggle / lazy-start wrapper for the carousel
- [configs/quickshell/ml4w-wallpaper/](configs/quickshell/ml4w-wallpaper/shell.qml) — standalone ML4W-style wallpaper carousel wired to end4's `switchwall.sh` and generated `colors.json`
- [configs/quickshell/ii/modules/waffle/looks/WTextField.qml](configs/quickshell/ii/modules/waffle/looks/WTextField.qml) — patched Waffle text field
- [configs/illogical-impulse/cornerOpen-snippet.json](configs/illogical-impulse/cornerOpen-snippet.json) — `sidebar.cornerOpen` snippet for cursor-proximity sidebars
- [scripts/verify.sh](scripts/verify.sh) — quick verification script for config, env, services, tools, fonts, and running shell

---

## 1. Back up existing configs (e.g. ML4W)

Before copying end4 files, preserve existing symlinks/directories with a timestamp:

```bash
ts="$(date +%Y%m%d-%H%M%S)"
for name in hypr quickshell fish kitty matugen mpv wlogout; do
  if [ -e "$HOME/.config/$name" ] || [ -L "$HOME/.config/$name" ]; then
    mv "$HOME/.config/$name" "$HOME/.config/${name}.ml4w-backup.${ts}"
  fi
done
```

> end4's `./setup install-files` also writes a backup under `~/ii-original-dots-backup`. In our run, backing up large icon trees made that folder ~1.7 GB.

## 2. Clone and copy end4 dotfiles

Clone `end-4/dots-hyprland` at the tested commit with submodules, then run `install-files` (skipping unrelated misc/fish/fontconfig bulk copies):

```bash
git clone --recursive https://github.com/end-4/dots-hyprland.git /tmp/end4-dots-hyprland
cd /tmp/end4-dots-hyprland
git checkout cbd6bd02f80547431d0e68b095f1d3ae4aeab201
git submodule update --init --recursive

./setup install-files --via-nix --skip-miscconf --skip-fish --skip-fontconfig -f
```

Verify the Hyprland Lua config parses:

```bash
hyprland --verify-config --config "$HOME/.config/hypr/hyprland.lua"
```

## 3. Install runtime packages and user-local helpers

### System packages (Pop!_OS / Ubuntu `resolute`)

Tested installed versions:

- `cava=0.10.7+dfsg-1`
- `dolphin=4:25.12.3-0ubuntu1`
- `fish=4.2.1-3.2`
- `fuzzel=1.12.0+ds-1build1`
- `starship=1.22.1-9ubuntu1`
- `swappy=1.5.1-2build1`
- `translate-shell=0.9.7.1-2build1`
- `wf-recorder=0.6.0-1build1`
- `wlogout=1.2.2-1build1`
- `wtype=0.4-3build1`
- `ydotool=1.0.4-3`

Install them with `apt`:

```bash
sudo apt-get update
sudo apt-get install -y \
  fuzzel dolphin cava wlogout swappy wf-recorder \
  wtype ydotool translate-shell fish starship
```

### User-local helpers

- **`matugen`**: expected at `~/.cargo/bin/matugen` (or anywhere on `PATH`).
- **`hyprshot`**: installed at `~/.local/bin/hyprshot` (`sha256sum`: `bded5ab3588ae5e5eb965faeadb1b5d6b9bd4688f7b6147311c835a406b7795b`).
- **`secret-tool`** (`libsecret-tools=0.21.7-2build1`): used by end4's `KeyringStorage`. Can be installed with `apt` or extracted user-locally without root:

```bash
set -euo pipefail
mkdir -p /tmp/end4-libsecret "$HOME/.local/share/end4/libsecret-tools" "$HOME/.local/bin"
cd /tmp/end4-libsecret
apt-get -o Acquire::ForceIPv4=true download libsecret-tools
dpkg-deb -x ./*.deb "$HOME/.local/share/end4/libsecret-tools"
install -m 0755 "$HOME/.local/share/end4/libsecret-tools/usr/bin/secret-tool" "$HOME/.local/bin/secret-tool"
```

## 4. Set up the Python 3.12 virtual environment

end4 reads `ILLOGICAL_IMPULSE_VIRTUAL_ENV` (default `~/.local/state/quickshell/.venv`).

```bash
# Install uv into ~/.local/bin if not already installed
curl -LsSf https://astral.sh/uv/install.sh | sh

"$HOME/.local/bin/uv" python install 3.12
"$HOME/.local/bin/uv" venv --python 3.12 "$HOME/.local/state/quickshell/.venv"
"$HOME/.local/bin/uv" pip install \
  --python "$HOME/.local/state/quickshell/.venv/bin/python" \
  -r requirements-frozen.txt
```

Verify key Python imports:

```bash
"$HOME/.local/state/quickshell/.venv/bin/python" -c \
  "import gi, cairo, dbus, numpy, cv2, pywayland; print('end4 Python imports ok')"
```

## 5. Install fonts

end4's `install-files` installs `Google Sans Flex` under `~/.local/share/fonts/illogical-impulse-google-sans-flex`. Place the remaining fonts under `~/.local/share/fonts/end4/`:

- `material-symbols/`: `MaterialSymbolsOutlined-VF.ttf`, `MaterialSymbolsRounded-VF.ttf`
- `readex-pro/`: `ReadexPro-VF.ttf`
- `rubik/`: `Rubik-VF.ttf`
- `space-grotesk/`: `SpaceGrotesk-VF.ttf`

Rebuild the font cache and verify matches:

```bash
fc-cache -fv
for f in 'Google Sans Flex' 'Rubik' 'Readex Pro' 'Space Grotesk' 'Material Symbols Rounded' 'Material Symbols Outlined'; do
  printf '%s -> %s\n' "$f" "$(fc-match -f '%{family}\n' "$f")"
done
```

## 6. Install missing Qt6 QML modules and persist paths

Quickshell on Pop!_OS failed on startup with:

```
module "Qt.labs.synchronizer" is not installed
```

Candidate package versions on Pop!_OS/Ubuntu `resolute`:

- `libqt6labssynchronizer6` (`6.10.2+dfsg-3`)
- `qml6-module-qt-labs-synchronizer` (`6.10.2+dfsg-3`)
- `qml6-module-org-kde-syntaxhighlighting` (`6.24.0-0ubuntu1`)

Either install them system-wide via `apt`, or extract them into `~/.local/share/end4/qt6-labs-synchronizer` (useful when Polkit/elevation isn't available):

```bash
set -euo pipefail
mkdir -p /tmp/end4-qt6 "$HOME/.local/share/end4/qt6-labs-synchronizer"
cd /tmp/end4-qt6
apt-get -o Acquire::ForceIPv4=true download \
  libqt6labssynchronizer6 \
  qml6-module-qt-labs-synchronizer \
  qml6-module-org-kde-syntaxhighlighting
for deb in ./*.deb; do
  dpkg-deb -x "$deb" "$HOME/.local/share/end4/qt6-labs-synchronizer"
done
```

When using the user-local extract, copy [configs/hypr/hyprland/env.lua](configs/hypr/hyprland/env.lua) to `~/.config/hypr/hyprland/env.lua` (see [patches/env.lua.diff](patches/env.lua.diff)). It uses a `prepend_unique_path` helper so repeated `hyprctl reload` runs do **not** duplicate entries in `QML_IMPORT_PATH` or `LD_LIBRARY_PATH`.

## 7. Apply Pop!_OS compatibility patches

Keep originals backed up under `~/ii-original-dots-backup/end4-user-config/` before editing.

1. **Avoid pulling in 21 extra KDE packages (`bluedevil`, `plasma-nm`)**:
   In `~/.config/quickshell/ii/modules/common/Config.qml` (see [patches/Config.qml.diff](patches/Config.qml.diff)), map:
   - `bluetooth`: `"blueman-manager"`
   - `network`: `"nm-connection-editor"`
   - `networkEthernet`: `"nm-connection-editor"`
2. **Fix unavailable `FluentWinUI3` style import**:
   Copy [configs/quickshell/ii/modules/waffle/looks/WTextField.qml](configs/quickshell/ii/modules/waffle/looks/WTextField.qml) to `~/.config/quickshell/ii/modules/waffle/looks/WTextField.qml` (see [patches/WTextField.qml.diff](patches/WTextField.qml.diff)).

## 8. Configure user services

Enable `ydotool.service` and mask `swaync.service` (end4 provides its own notification UI, and SwayNC otherwise fails/conflicts):

```bash
systemctl --user enable --now ydotool.service
systemctl --user mask --now swaync.service
systemctl --user reset-failed swaync.service || true
```

---

## 9. Custom desktop tweaks

### Default floating windows

Copy [configs/hypr/custom/rules.lua](configs/hypr/custom/rules.lua) to `~/.config/hypr/custom/rules.lua`:

```lua
-- Default all windows to floating instead of tiled
hl.window_rule({ match = { class = ".*" }, float = true })
```

Newly opened windows launch floating; existing open windows can be toggled with `SUPER + ALT + Space`.

### Left and right sidebars on cursor proximity

In `~/.config/illogical-impulse/config.json`, update `sidebar.cornerOpen` to match [configs/illogical-impulse/cornerOpen-snippet.json](configs/illogical-impulse/cornerOpen-snippet.json):

```json
"cornerOpen": {
  "bottom": false,
  "clickless": true,
  "clicklessCornerEnd": false,
  "clicklessCornerVerticalOffset": 1,
  "cornerRegionHeight": 5,
  "cornerRegionWidth": 250,
  "enable": true,
  "valueScroll": true,
  "visualize": false
}
```

- `clickless: true` enables hover-to-open in the top-left and top-right `250×5` px corner regions.
- `clicklessCornerEnd: false` matches end4's settings UI and prevents double-toggling closed when sliding into the absolute corner edge.

### ML4W wallpaper carousel (wired to end4)

Copy [configs/quickshell/ml4w-wallpaper/](configs/quickshell/ml4w-wallpaper/shell.qml) to `~/.config/quickshell/ml4w-wallpaper/` and [configs/hypr/custom/scripts/ml4w-wallpaper-carousel.sh](configs/hypr/custom/scripts/ml4w-wallpaper-carousel.sh) to `~/.config/hypr/custom/scripts/ml4w-wallpaper-carousel.sh`:

```bash
cp -r configs/quickshell/ml4w-wallpaper "$HOME/.config/quickshell/"
install -Dm755 configs/hypr/custom/scripts/ml4w-wallpaper-carousel.sh \
  "$HOME/.config/hypr/custom/scripts/ml4w-wallpaper-carousel.sh"
```

What it does:

- Keeps ML4W's scaling horizontal `PathView` card carousel, backdrop crossfade, arrow keys, mouse wheel, click-to-apply, and Escape/click-outside-to-close.
- Reads wallpapers from `~/.config/ml4w/settings/wallpaper-folder` (defaults to `~/.config/ml4w/wallpapers`).
- Tracks end4's active wallpaper from `~/.config/illogical-impulse/config.json` (`.background.wallpaperPath`).
- Reads and watches end4's generated Material You palette at `~/.local/state/quickshell/user/generated/colors.json`.
- Applies the chosen wallpaper via `~/.config/quickshell/ii/scripts/colors/switchwall.sh --image <path>` so end4's background and matugen theme update together (without restarting Waybar or SwayNC).
- Toggles instantly via IPC if already running; otherwise starts on first press with `ML4W_WALLPAPER_OPEN_ON_START=1`.

### Bind `SUPER + W` to the ML4W wallpaper carousel

Copy [configs/hypr/custom/keybinds.lua](configs/hypr/custom/keybinds.lua) to `~/.config/hypr/custom/keybinds.lua`:

```lua
hl.unbind("SUPER + W")
hl.unbind("CTRL + SUPER + T")
hl.bind("SUPER + W", hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/ml4w-wallpaper-carousel.sh"), { description = "Shell: Change wallpaper (ML4W)" })
```

> `SUPER + W` previously launched the browser; rebind your browser to another shortcut if you want a dedicated keybind for it.

---

## 10. Verification

Run [scripts/verify.sh](scripts/verify.sh) or check manually:

```bash
hyprland --verify-config
hyprctl reload
hyprctl configerrors
hyprctl binds -j | jq -r '.[] | select(.key == "W" or .key == "T") | "\(.modmask)\t\(.key)\t\(.dispatcher)\t\(.description)"'
```

To test launching Quickshell **through Hyprland** using the exact `execs.lua` command (note that Hyprland `0.57.2` expects Lua syntax inside `hyprctl dispatch`):

```bash
hyprctl dispatch 'hl.dsp.exec_cmd("qs -c $qsConfig")'
sleep 5
qs_pid="$(pgrep -xo -f '^qs -c ii$' || pgrep -f '^qs -c ii$' | head -n 1)"
tr '\0' '\n' < "/proc/$qs_pid/environ" | grep -E '^(QML_IMPORT_PATH|LD_LIBRARY_PATH|ILLOGICAL_IMPULSE_VIRTUAL_ENV|qsConfig)=' | sort
hyprctl -j layers | jq '[.[] | .levels[][] | select(.namespace | startswith("quickshell"))] | map(.namespace)'
```

Check the latest Quickshell log under `/run/user/$(id -u)/quickshell/by-pid/$qs_pid/log.log` for `Configuration Loaded` and confirm there are no `Qt.labs.synchronizer`, `FluentWinUI3`, or `secret-tool` launch errors.

To test the ML4W wallpaper carousel through Hyprland:

```bash
hyprctl dispatch 'hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/ml4w-wallpaper-carousel.sh")'
sleep 2
qs -c ml4w-wallpaper ipc call wallpaper-carousel isOpen
hyprctl -j layers | jq '[.[] | .levels[][] | select(.namespace == "ml4w-wallpaper-carousel")] | length'
qs -c ml4w-wallpaper ipc call wallpaper-carousel close
```

At login, select the **Hyprland** Wayland session (not **Hyprland (UWSM)**).

---

## Rollback to ML4W backups

If you want to revert to the previous ML4W links preserved in `~/.config/*.ml4w-backup.*`:

```bash
# Replace TIMESTAMP with the actual suffix shown by: ls -ld ~/.config/*.ml4w-backup.*
mv "$HOME/.config/hypr" "$HOME/.config/hypr.end4-backup"
mv "$HOME/.config/quickshell" "$HOME/.config/quickshell.end4-backup"
mv "$HOME/.config/hypr.ml4w-backup.TIMESTAMP" "$HOME/.config/hypr"
mv "$HOME/.config/quickshell.ml4w-backup.TIMESTAMP" "$HOME/.config/quickshell"
systemctl --user unmask swaync.service || true
```

## Known non-blocking notes

- Quickshell may log missing locale translation files (e.g. `translations/en_GB.json`), missing `wallpaper/category.txt`, and minor upstream QML undefined-property warnings.
- Upstream `env.lua` prepends to `XDG_DATA_DIRS` on every `hyprctl reload`; only `QML_IMPORT_PATH` and `LD_LIBRARY_PATH` were updated to deduplicate.
- `mpris-proxy.service` and `obex.service` Bluetooth user services were unrelated pre-existing failures on the reference machine.
- `SUPER + W` replaces end4's default browser binding; bind your browser elsewhere if needed.

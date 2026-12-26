# end4 (`end-4/dots-hyprland`) on Pop!_OS 26.04 LTS

Reproducible setup guide, exact commands, compatibility patches, and optional config tweaks for running [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (Quickshell) on Pop!_OS 26.04 LTS (`resolute`).

## Tested environment

| Component | Version / Ref |
| --- | --- |
| OS | Pop!_OS 26.04 LTS (`resolute`, `ID=pop`, `ID_LIKE="ubuntu debian"`) |
| Hyprland | `0.57.2` (commit `11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947`, Lua config) |
| Quickshell | `0.3.2` |
| end4 dotfiles | `https://github.com/end-4/dots-hyprland.git` @ `cbd6bd02f80547431d0e68b095f1d3ae4aeab201` |
| Python tooling | `uv 0.14.0`, Python `3.12.16` |
| `matugen` | `4.2.0` |
| `hyprshot` | `Gustash/Hyprshot` @ `f95068db7765b85a2bbae0f083e29074d7bee027` |

## Why Pop!_OS needs manual steps

`end-4/dots-hyprland`'s `./setup` script classifies Pop!_OS as an unsupported `fallback` distro and forces its experimental `--via-nix` path. This guide skips Nix, installs the dotfiles with `./setup install-files`, installs runtime dependencies from Pop!_OS/Ubuntu repositories (plus user-local installs where needed), and applies three minimal Pop!_OS compatibility patches.

## Repository layout

- [README.md](README.md) — full step-by-step guide, commands, verification, and rollback
- [requirements-frozen.txt](requirements-frozen.txt) — 33 pinned Python packages installed in `~/.local/state/quickshell/.venv`
- [patches/env.lua.diff](patches/env.lua.diff) — adds deduplicated user-local Qt paths to Hyprland's `env.lua`
- [patches/Config.qml.diff](patches/Config.qml.diff) — maps Bluetooth and network actions to `blueman-manager` and `nm-connection-editor`
- [patches/WTextField.qml.diff](patches/WTextField.qml.diff) — removes unavailable `QtQuick.Controls.FluentWinUI3` import
- [configs/hypr/hyprland/env.lua](configs/hypr/hyprland/env.lua) — patched Hyprland environment file
- [configs/quickshell/ii/modules/waffle/looks/WTextField.qml](configs/quickshell/ii/modules/waffle/looks/WTextField.qml) — patched Waffle text field
- [configs/hypr/custom/rules.lua](configs/hypr/custom/rules.lua) — optional: default floating windows rule
- [configs/illogical-impulse/cornerOpen-snippet.json](configs/illogical-impulse/cornerOpen-snippet.json) — optional: `sidebar.cornerOpen` snippet for hover-to-open sidebars
- [scripts/verify.sh](scripts/verify.sh) — quick verification script for config, env, services, tools, fonts, and running shell

---

## 0. Clone this repo

```bash
git clone https://github.com/Slicer-sum/end4-popos-setup.git
cd end4-popos-setup
```

The patch and copy commands below assume you run them from inside `end4-popos-setup`.

## 1. Back up existing configs

Before copying end4 files, preserve any existing Hyprland/Quickshell/related configs with a timestamp:

```bash
ts="$(date +%Y%m%d-%H%M%S)"
for name in hypr quickshell fish kitty matugen mpv wlogout; do
  if [ -e "$HOME/.config/$name" ] || [ -L "$HOME/.config/$name" ]; then
    mv "$HOME/.config/$name" "$HOME/.config/${name}.backup.${ts}"
  fi
done
```

> end4's `./setup install-files` also writes a backup under `~/ii-original-dots-backup`. If you already have large icon trees under `~/.local/share/icons`, that backup can grow to ~1.7 GB.

## 2. Clone and copy end4 dotfiles

Clone `end-4/dots-hyprland` at the tested commit with submodules, then run `install-files` (skipping unrelated misc/fish/fontconfig bulk copies):

```bash
git clone --recursive https://github.com/end-4/dots-hyprland.git /tmp/end4-dots-hyprland
(
  cd /tmp/end4-dots-hyprland
  git checkout cbd6bd02f80547431d0e68b095f1d3ae4aeab201
  git submodule update --init --recursive
  ./setup install-files --via-nix --skip-miscconf --skip-fish --skip-fontconfig -f
)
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

### `hyprshot`

Download the tested commit of `Gustash/Hyprshot`, verify its SHA-256, and install to `~/.local/bin/hyprshot`:

```bash
mkdir -p "$HOME/.local/bin"
curl -fsSL \
  "https://raw.githubusercontent.com/Gustash/Hyprshot/f95068db7765b85a2bbae0f083e29074d7bee027/hyprshot" \
  -o /tmp/end4-hyprshot
echo "bded5ab3588ae5e5eb965faeadb1b5d6b9bd4688f7b6147311c835a406b7795b  /tmp/end4-hyprshot" | sha256sum -c -
install -m 0755 /tmp/end4-hyprshot "$HOME/.local/bin/hyprshot"
```

### `matugen` (`v4.2.0`)

Install the official prebuilt binary to `~/.local/bin/matugen`:

```bash
mkdir -p "$HOME/.local/bin"
curl -fsSL \
  "https://github.com/InioX/matugen/releases/download/v4.2.0/matugen-4.2.0-x86_64.tar.gz" \
  | tar -xzf - -C "$HOME/.local/bin" matugen
chmod 0755 "$HOME/.local/bin/matugen"
matugen --version
```

*(Alternatively, with Rust/Cargo installed: `cargo install matugen --version 4.2.0`, which installs to `~/.cargo/bin/matugen`.)*

### `secret-tool` (`libsecret-tools=0.21.7-2build1`)

Used by end4's `KeyringStorage`. Install with `sudo apt-get install -y libsecret-tools`, or extract user-locally without root:

```bash
set -euo pipefail
mkdir -p /tmp/end4-libsecret "$HOME/.local/share/end4/libsecret-tools" "$HOME/.local/bin"
(
  cd /tmp/end4-libsecret
  apt-get -o Acquire::ForceIPv4=true download libsecret-tools
  dpkg-deb -x ./*.deb "$HOME/.local/share/end4/libsecret-tools"
)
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

end4's `install-files` installs `Google Sans Flex` under `~/.local/share/fonts/illogical-impulse-google-sans-flex`. Download the remaining five variable fonts (plus their licenses) under `~/.local/share/fonts/end4/`:

```bash
set -euo pipefail
font_base="$HOME/.local/share/fonts/end4"
mkdir -p "$font_base/material-symbols" "$font_base/readex-pro" "$font_base/rubik" "$font_base/space-grotesk"

# Material Symbols Outlined & Rounded (Apache-2.0)
curl -fsSL \
  "https://raw.githubusercontent.com/google/material-design-icons/master/variablefont/MaterialSymbolsOutlined%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf" \
  -o "$font_base/material-symbols/MaterialSymbolsOutlined-VF.ttf"
curl -fsSL \
  "https://raw.githubusercontent.com/google/material-design-icons/master/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf" \
  -o "$font_base/material-symbols/MaterialSymbolsRounded-VF.ttf"
curl -fsSL \
  "https://raw.githubusercontent.com/google/material-design-icons/master/LICENSE" \
  -o "$font_base/material-symbols/LICENSE"

# Readex Pro (OFL-1.1)
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/readexpro/ReadexPro%5BHEXP%2Cwght%5D.ttf" \
  -o "$font_base/readex-pro/ReadexPro-VF.ttf"
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/readexpro/OFL.txt" \
  -o "$font_base/readex-pro/OFL.txt"

# Rubik (OFL-1.1)
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/Rubik%5Bwght%5D.ttf" \
  -o "$font_base/rubik/Rubik-VF.ttf"
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/rubik/OFL.txt" \
  -o "$font_base/rubik/OFL.txt"

# Space Grotesk (OFL-1.1)
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf" \
  -o "$font_base/space-grotesk/SpaceGrotesk-VF.ttf"
curl -fsSL \
  "https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/OFL.txt" \
  -o "$font_base/space-grotesk/OFL.txt"

fc-cache -fv
```

Verify font resolution:

```bash
for f in 'Google Sans Flex' 'Rubik' 'Readex Pro' 'Space Grotesk' 'Material Symbols Rounded' 'Material Symbols Outlined'; do
  printf '%s -> %s\n' "$f" "$(fc-match -f '%{family}\n' "$f")"
done
```

## 6. Install missing Qt6 QML modules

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
(
  cd /tmp/end4-qt6
  apt-get -o Acquire::ForceIPv4=true download \
    libqt6labssynchronizer6 \
    qml6-module-qt-labs-synchronizer \
    qml6-module-org-kde-syntaxhighlighting
  for deb in ./*.deb; do
    dpkg-deb -x "$deb" "$HOME/.local/share/end4/qt6-labs-synchronizer"
  done
)
```

If you install these packages system-wide via `apt`, you can skip `patches/env.lua.diff`. If you extracted them into `~/.local/share/end4/qt6-labs-synchronizer`, apply `patches/env.lua.diff` in Step 7 so Hyprland exports `QML_IMPORT_PATH` and `LD_LIBRARY_PATH` without duplicating entries on reload.

## 7. Apply the three Pop!_OS compatibility patches

Back up the upstream end4 files first, dry-run the patches, then apply them from the root of this repo:

```bash
set -euo pipefail
backup_dir="$HOME/ii-original-dots-backup/end4-user-config"
mkdir -p "$backup_dir"
cp -n "$HOME/.config/hypr/hyprland/env.lua" "$backup_dir/env.lua"
cp -n "$HOME/.config/quickshell/ii/modules/common/Config.qml" "$backup_dir/Config.qml"
cp -n "$HOME/.config/quickshell/ii/modules/waffle/looks/WTextField.qml" "$backup_dir/WTextField.qml"

# Dry run first
for p in patches/env.lua.diff patches/Config.qml.diff patches/WTextField.qml.diff; do
  patch --dry-run -p1 -d "$HOME" < "$p"
done

# Apply all three patches
for p in patches/env.lua.diff patches/Config.qml.diff patches/WTextField.qml.diff; do
  patch -p1 -d "$HOME" < "$p"
done
```

What each patch does:

- [patches/env.lua.diff](patches/env.lua.diff) — adds a `prepend_unique_path` helper to `~/.config/hypr/hyprland/env.lua` so user-local Qt paths are exported into `QML_IMPORT_PATH` and `LD_LIBRARY_PATH` without duplicating on repeated `hyprctl reload` runs.
- [patches/Config.qml.diff](patches/Config.qml.diff) — maps `bluetooth` → `blueman-manager` and `network`/`networkEthernet` → `nm-connection-editor` (avoids pulling in 21 extra KDE packages for `bluedevil` + `plasma-nm`).
- [patches/WTextField.qml.diff](patches/WTextField.qml.diff) — removes the unavailable `QtQuick.Controls.FluentWinUI3` import (Ubuntu/Pop Qt uses Basic Controls).

## 8. Configure user services

Enable `ydotool.service` and mask `swaync.service` (end4 provides its own notification UI, and SwayNC otherwise fails/conflicts):

```bash
systemctl --user enable --now ydotool.service
systemctl --user mask --now swaync.service
systemctl --user reset-failed swaync.service || true
```

---

## 9. Optional tweaks

These tweaks are independent of the Pop!_OS compatibility steps above:

### Default floating windows

Copy [configs/hypr/custom/rules.lua](configs/hypr/custom/rules.lua) to `~/.config/hypr/custom/rules.lua`:

```bash
install -Dm644 configs/hypr/custom/rules.lua "$HOME/.config/hypr/custom/rules.lua"
```

```lua
-- Default all windows to floating instead of tiled
hl.window_rule({ match = { class = ".*" }, float = true })
```

Newly opened windows launch floating; existing open windows can be toggled with `SUPER + ALT + Space`.

### Left and right sidebars on cursor proximity

In `~/.config/illogical-impulse/config.json`, update `sidebar.cornerOpen` to match [configs/illogical-impulse/cornerOpen-snippet.json](configs/illogical-impulse/cornerOpen-snippet.json):

```bash
jq '.sidebar.cornerOpen.clickless = true | .sidebar.cornerOpen.clicklessCornerEnd = false' \
  "$HOME/.config/illogical-impulse/config.json" > /tmp/ii-config.json \
  && mv /tmp/ii-config.json "$HOME/.config/illogical-impulse/config.json"
```

- `clickless: true` enables hover-to-open in the top-left and top-right `250×5` px corner regions.
- `clicklessCornerEnd: false` matches end4's settings UI and prevents double-toggling closed when sliding into the absolute corner edge.

---

## 10. Verification

Run [scripts/verify.sh](scripts/verify.sh) or check manually:

```bash
bash scripts/verify.sh
```

To test launching Quickshell **through Hyprland** using the exact `execs.lua` command (note that Hyprland `0.57.2` expects Lua syntax inside `hyprctl dispatch`):

```bash
hyprland --verify-config
hyprctl reload
hyprctl configerrors
hyprctl dispatch 'hl.dsp.exec_cmd("qs -c $qsConfig")'
sleep 5
qs_pid="$(pgrep -xo -f '^qs -c ii$' || pgrep -f '^qs -c ii$' | head -n 1)"
tr '\0' '\n' < "/proc/$qs_pid/environ" | grep -E '^(QML_IMPORT_PATH|LD_LIBRARY_PATH|ILLOGICAL_IMPULSE_VIRTUAL_ENV|qsConfig)=' | sort
hyprctl -j layers | jq '[.[] | .levels[][] | select(.namespace | startswith("quickshell"))] | map(.namespace)'
```

Check the latest Quickshell log under `/run/user/$(id -u)/quickshell/by-pid/$qs_pid/log.log` for `Configuration Loaded` and confirm there are no `Qt.labs.synchronizer`, `FluentWinUI3`, or `secret-tool` launch errors.

At login, select the **Hyprland** Wayland session (not **Hyprland (UWSM)**).

---

## Rollback

To revert to backups created in Step 1:

```bash
# Replace TIMESTAMP with the actual suffix shown by: ls -ld ~/.config/*.backup.*
mv "$HOME/.config/hypr" "$HOME/.config/hypr.end4-backup"
mv "$HOME/.config/quickshell" "$HOME/.config/quickshell.end4-backup"
mv "$HOME/.config/hypr.backup.TIMESTAMP" "$HOME/.config/hypr"
mv "$HOME/.config/quickshell.backup.TIMESTAMP" "$HOME/.config/quickshell"
systemctl --user unmask swaync.service || true
```

## Known non-blocking notes

- Quickshell may log missing locale translation files (e.g. `translations/en_GB.json`), missing `wallpaper/category.txt`, and minor upstream QML undefined-property warnings.
- Upstream `env.lua` prepends to `XDG_DATA_DIRS` on every `hyprctl reload`; only `QML_IMPORT_PATH` and `LD_LIBRARY_PATH` were updated to deduplicate.
- `mpris-proxy.service` and `obex.service` Bluetooth user services were unrelated pre-existing failures on the reference machine.

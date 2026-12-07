# Omarchy addon dependencies (research, 2026-12-07)

Which programs Omarchy community plugins and themes need, and what Valhalla is missing.
Shared doc with the same content: https://claude.ai/artifact/EVG1s5A3oqP45GS6f9FVPA
Raw data: `docs/addon-research/` (command counts per plugin, README requirement sections, samples).

## Sample
- Plugins: 80 repos (106 plugins) – 50 most-starred from github.com/omacom/omarchy-plugin-marketplace (7,463 listed) + 30 random. Commands found where the code runs them (QML `command:`, shell, Python subprocess, Rust/Go exec).
- Themes: 45 repos from omarchytheme.com (github.com/limehawk/omarchy-theme-website) – 25 most-starred + 20 random.

## Findings
- Already in Valhalla: hyprctl (51% of plugins), jq (48%), python3 (41%), git (34%), curl (26%), wl-clipboard, notify-send, xdg-open, ImageMagick, ffmpeg, grim/slurp, gh, gum, socat, inotify-tools, bubblewrap, PyGObject, Pillow, PyYAML, qt6-qtmultimedia.
- Themes: colors.toml, backgrounds, btop, chromium work. 71% ship neovim.lua (LazyVim spec → needs Neovim + git), 40% vscode.json (Omarchy installs the extension into VS Code). Waybar/mako/walker/swayosd/hyprlock files are Omarchy-3 leftovers, unused on 4.x. Yaru icons not needed.
- 17/80 plugins call pacman in their install scripts (fails here → Fedora package or Distrobox). Some call omarchy-* commands Omarchy 4.6 lacks (omarchy-action, -system-shutdown, -voxtype-status …: forks/other versions).

## Missing, by priority (size = added to this image incl. deps, dnf5 dry run, no weak deps)
| Tier | Package | Plugins | Download | Installed |
|---|---|---|---|---|
| done (build df06c5b) | mpv, neovim, powerprofilesctl | 5% / 71% of themes / 2% | – | – |
| 1 | openssl | 6% | 1 MiB | 2 MiB |
| 1 | zenity | 4% | 3 MiB | 5 MiB |
| 1 | cava | 2% (+27% of themes) | 0.1 MiB | 0.2 MiB |
| 1 | libxkbcommon-utils (xkbcli) | 2% | 0.1 MiB | 0.2 MiB |
| 2 | librsvg2-tools (rsvg-convert) | few | 2 MiB | 6 MiB |
| 2 | nautilus-python | 1% | <0.1 MiB | 0.1 MiB |
| 2 | ydotool (needs a service) | 1% | <0.1 MiB | 0.1 MiB |
| 2 | python3-evdev, python3-cryptography | 1% each | 2 MiB | 10 MiB |
| 3 AI block | nodejs + nodejs-npm | 9% | 25 MiB | 97 MiB |
| 3 AI block | uv | 4% | 13 MiB | 41 MiB |
| 3 AI block | python3-numpy | 4% | 20 MiB | 110 MiB |
| 3 backup block | rclone / restic | 2% / 1% | 31 / 13 MiB | 115 / 45 MiB |
| skip | qt6-qtwebengine | 1% | 104 MiB | 304 MiB |
| skip | gpu-screen-recorder | 1% | not in Fedora | – |
| Flatpak | LocalSend | few | Flathub | – |
| later | Material Symbols font | 4% | not in Fedora | – |

Tiers 1+2 ≈ 24 MiB installed (<1% of the 4.3 GB image). Tier 3 belongs to the stage-2 AI and network/backup decisions.

## Decision and real cost (2026-12-07, commit 907695c, CI run 47762468061)
Installed: tiers 1 + 2 (without ydotool – root service that can type into any window), the AI block and the backup block, plus the Material Symbols font (Outlined, Rounded, Sharp from github.com/google/material-design-icons, Apache-2.0, 33 MB).
- Packages: 26, 428 MiB installed (estimate above: ~431 MiB).
- Image: 4.01 → 4.19 GiB compressed download (+0.18 GiB), still 65 layers.
- Build audit: 0 failures; Material Symbols listed by fontconfig.

## Stage 2, real cost (RC1, commit cc6e7a8, CI run 47822289914)
- Build log: `Stage 2: 254 packages, 2013 MiB installed` (without llama-cpp and ROCm; the first RC1 build with them added 7.1 GiB).

## Stage 2 with native Steam (commit 4244f46, CI run 47927744856)
- Build log: `Stage 2: 441 packages, 2704 MiB installed` – Steam, GameMode, MangoHud and the 32-bit Mesa/Vulkan libraries add 187 packages, about 690 MiB.

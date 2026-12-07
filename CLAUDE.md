# Valhalla Hyprland (TUXEDO) – notes for Claude

You are probably running **inside a Valhalla system** (a VM or the TUXEDO laptop) to check it, find what's broken and fix it in this repo. Read this first.

## What this is

An image-based (bootc) Fedora 45 system: Hyprland 0.57 + **Omarchy's desktop** (Quickshell shell, Lua Hyprland config, themes, ~690 `omarchy-*` scripts) ported from Arch. Goal: Omarchy's look and workflow on an immutable base, tuned for agentic work. Sibling repo: Valhalla-COSMIC (same pipeline, COSMIC desktop).

Owner: Markus (Austria, German keyboard). Talks English. Wants to be asked before bigger changes; small, clearly-scoped fixes are fine.

## The four layers – decide where a fix belongs

| Layer | What | Where it's defined |
|---|---|---|
| 1. System (image) | drivers, Hyprland, Quickshell, Omarchy code, terminal (foot), browser (Chromium), every command Omarchy's scripts/menus/bindings call | `Containerfile`, `build_files/` |
| 2. Desktop (Omarchy) | bar, dock, applets, menu, keybindings | Omarchy upstream in `/usr/share/omarchy`; Valhalla changes via `build_files/menu-patch.py`, `build_files/overrides/`, `build_files/steps/40-omarchy.sh` |
| 3. User apps | GUI apps → Flatpak (Bazaar store, `valhalla-flatpak`); CLIs → official user installers (`valhalla-install-ai-cli`), Distrobox | at runtime, per user |
| 4. Settings | `~/.config`, `~/.local/state/omarchy` | seeded by `/usr/libexec/valhalla-session` at login, never overwritten |

**Never** use or suggest `pacman`/AUR. `/usr` is read-only. A missing command is fixed in layer 1 (add the Fedora package in `build_files/steps/20-hyprland.sh`) or by hiding/re-pointing the thing that needs it (layer 2).

## The typical bug: Arch names vs Fedora names

Omarchy expects Arch's names for packages, commands and `.desktop` files. Examples already fixed:
- terminal lookup wants `foot.desktop` (Fedora ships `org.codeberg.dnkl.foot.desktop`) → Omarchy's own entry installed
- browser: Omarchy wants `chromium.desktop` / `chromium`, Fedora has `chromium-browser` → alias + default
- `omarchy-pkg-present/missing` map Arch package names to commands (`build_files/overrides/`)
- **every** app launch is `uwsm-app -- <cmd>`; `uwsm-app` is an optional part of uwsm that Arch ships and the COPR package doesn't → installed from uwsm's source in `20-hyprland.sh`. Symptom when missing: "launching…" and nothing opens

## First thing to run

```bash
valhalla-doctor            # what's broken right now (exit code = failures)
valhalla-doctor --logs     # + recent session errors
valhalla-debug             # writes a full log bundle to ~/valhalla-debug-*.txt
```

Useful places: `journalctl --user -b -t omarchy-shell` (bar/dock/menu), `hyprctl configerrors`, `~/.local/state/omarchy/valhalla-session.log`, `bootc status`.

## Try a fix on the running system before committing

- Layer 2/4 files: copy into `~/.config/...` or edit there – Omarchy reads user files first.
- System files: `sudo bootc usr-overlay` makes `/usr` writable **until the next reboot** – edit, test, then put the real change in the repo.
- Menu changes: edit `build_files/menu-patch.py`, run `python3 build_files/menu-patch.py /tmp/menu.jsonc` on a copy of `/usr/share/omarchy/default/omarchy/omarchy-menu.jsonc`, then `omarchy-menu refresh`.

## Testing right now: release candidate 1

`docs/rc1-test.md` lists what the 2026-12-07 builds added (Valhalla icon set as default, stage-2 software, Docker/Tailscale/libvirt services, firewall) and how to test each part. Its last section, "Fewer outside dependencies", is the newest: the screensaver is Omarchy's original again (no patches – don't bring them back without asking), downloads are pinned in `versions.env`, and the shutdown screen gets the Valhalla logo after an update. Work through it after the upgrade and report to Markus; the ISO is built once it passes.

## Repo map

| Path | What |
|---|---|
| `Containerfile` | 4 stages: titlebar plugin build, Quickshell build, screensaver build, OS image |
| `build_files/versions.env` | pinned versions and checksums (Hyprland series, Omarchy commit, Quickshell commit, titlebars, llama.cpp, screensaver, Handy, Nerd Font, Material Symbols). Markus wants outside dependencies kept few and pinned: no `releases/latest`, no branch names, except Claude desktop |
| `build_files/build-titlebars.sh`, `build-quickshell.sh`, `build-screensaver.sh` | build stages (plugin/Quickshell must match the image's Hyprland/Qt exactly; screensaver = Omarchy's Rust screensaver with Valhalla's art) |
| `build_files/steps/*.sh` | run in order: repos, codecs, Hyprland stack, TUXEDO, stage-2 software, Omarchy, fonts, login screen, system, boot look, audit |
| `build_files/icons/valhalla/` | the Valhalla icon set (default): templates written by `valhalla-src/generate.js` from `valhalla-src/icons.js` and `valhalla-src/cosmic-icons.js` (taken over from Valhalla-COSMIC, these win). The drawings are Markus's approved ones – fix names and wiring, don't redraw. A drawing that changes in Valhalla-COSMIC is ported here, not re-invented |
| `build_files/sddm/valhalla.conf` | login screen look (config for sddm-astronaut-theme) |
| `build_files/menu-patch.py` | Omarchy menu → Valhalla (Flatpaks, removed Arch-only entries, guards) |
| `build_files/overrides/` | Valhalla versions of Omarchy commands (update via bootc, package checks via rpm) |
| `system_files/` | copied into the image as-is (`valhalla-*` commands, session, services) |
| `.github/workflows/build.yml` | CI: builds + pushes `ghcr.io/markus-peter/valhalla-hyprland-tuxedo:latest` on every push to `main` and daily |

## Ship a change

1. Edit, commit to `main` with a clear message, push (needs `gh auth login` once).
2. CI builds (~16 min): `gh run watch` / `gh run list -R Markus-Peter/Valhalla-Hyprland-Tuxedo`. The build ends with the `valhalla-doctor --static` audit; a failed check (✗) fails the build. When you find a new must-have command, add it to the lists in `valhalla-doctor` so the build checks it from then on.
3. On the system: `sudo bootc upgrade && systemctl reboot`, log in with **Valhalla (Hyprland)**, run `valhalla-doctor`.

A push cancels a build that is still running – batch related fixes into one push.

## Shell-script gotchas seen in this repo

- `set -o pipefail` + `cmd | grep -q` → SIGPIPE, exit 141. Write to a file, then grep.
- `test a && test b` doesn't stop `set -e` when `a` fails. One test per line.
- `find dir -name 'x-*'` also matches `dir` itself – use exact paths.
- `cp -n` fails on newer coreutils – use `cp --update=none`.
- `((n++))` returns failure when `n` was 0 – it breaks `cond && fail … || ok …` chains and `set -e`. Use `n=$((n + 1))`.

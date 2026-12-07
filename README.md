# Valhalla Hyprland (TUXEDO)

An immutable (bootc / atomic) Fedora image for the **TUXEDO InfinityBook Pro AMD Gen10**, with **Hyprland** and **Omarchy's desktop** on top – the sibling of [Valhalla-COSMIC](https://github.com/Markus-Peter/Valhalla-COSMIC).

**Stage 1 – the desktop first.** This image deliberately ships almost no apps yet. The goal is a beautiful, working desktop: bar, dock, launcher, notifications, lock screen, themes, and windows with **minimize / maximize / close** buttons. Apps, dictation (Superwhisper) and the agentic tooling follow once that is right.

| Part | Where it comes from |
|---|---|
| Base | Fedora Sway Atomic 45 (`quay.io/fedora-ostree-desktops/sway-atomic`) – only as a Wayland base: SDDM, PipeWire, NetworkManager, portals |
| Hyprland 0.57 | COPR [nett00n/hyprland](https://copr.fedorainfracloud.org/coprs/nett00n/hyprland/) (+ uwsm, portal) |
| Quickshell | **built during the build** from the exact commit + patches Omarchy uses (`build_files/patches/quickshell/`) |
| Desktop shell, Lua config, themes | [Omarchy](https://github.com/omacom/omarchy) 4.6.0 (MIT), pinned in `build_files/versions.env` |
| Window titlebars (min / max / close) | [omarchy-hyprland-titlebars](https://github.com/omacom/omarchy-hyprland-titlebars), **compiled during the build against the exact Hyprland in the image** |
| TUXEDO | kernel modules built into the image + TUXEDO Control Center (same as Valhalla-COSMIC) |
| Codecs | full ffmpeg + GStreamer (RPM Fusion) |

## How it is put together

| Path | What |
|---|---|
| `Containerfile` | Stage 1 builds the titlebar plugin, stage 2 the OS image |
| `build_files/versions.env` | Pinned versions: Hyprland series, Omarchy commit, titlebars, backgrounds |
| `build_files/build-quickshell.sh` | Quickshell build stage (Omarchy's commit + patches); records the Qt it was built against |
| `build_files/build-titlebars.sh` | Plugin build stage; records the Hyprland build it was compiled against |
| `build_files/steps/00-repos.sh` | Hyprland COPR, TUXEDO, RPM Fusion |
| `build_files/steps/10-codecs.sh` | Full codecs |
| `build_files/steps/20-hyprland.sh` | Hyprland (exact build), plugin, Quickshell, runtime tools |
| `build_files/steps/30-tuxedo.sh` | TUXEDO modules for the image kernel + TCC |
| `build_files/steps/35-software.sh` | Stage-2 software: local-LLM tools, compilers, virt-manager/libvirt/QEMU, Docker, Tailscale, VPN clients, printing, Handy, Claude desktop |
| `build_files/icons/valhalla/` | Valhalla icon set (default; 80 drawings, recoloured per theme), written by `valhalla-src/generate.js` |
| `build_files/steps/40-omarchy.sh` | Omarchy installed into `/usr/share/omarchy` + `/etc/skel`, Valhalla tweaks |
| `build_files/steps/45-fonts.sh` | JetBrains Mono Nerd Font |
| `build_files/steps/50-login.sh` | Login screen: SDDM theme (sddm-astronaut-theme + `build_files/sddm/valhalla.conf`), load-tested during the build |
| `build_files/steps/60-system.sh` | Display manager, sessions, keyboard, services, signing policy, branding |
| `build_files/steps/70-audit.sh` | `valhalla-doctor --static`: fails the build if something Omarchy needs is missing |
| `build_files/overrides/` | Fedora/bootc versions of Omarchy commands that would call `pacman` |

### Valhalla changes to Omarchy

- **Floating is the default layout** for every workspace → titlebars with minimize / maximize / close, and the dock. `Super + L` switches a workspace to tiling or scrolling; `Super + M` minimizes to the dock.
- **Updates** (`omarchy-update`, the update indicator) use `bootc` – the whole image is replaced, the old one stays in the boot menu.
- **Menu** (`build_files/menu-patch.py`): every entry was checked. Install / Remove for GUI apps (browsers, editors, chat, games) use **Flatpaks from Flathub**, installed per user (`valhalla-flatpak`); Claude Code and OpenCode use their official installers into your home folder (`valhalla-install-ai-cli`). Entries that only make sense on Arch (pacman/AUR packages, kernels, release channels, snapshots, Limine/initramfs, input-method packages, region mirrors) are removed. Entries that need an optional tool (OCR, QR, screen recording) only show when it's installed. Under Setup → Defaults only installed browsers / terminals / editors are offered.

## Try it

**In a VM first** (virt-manager): install any Fedora Atomic ISO (e.g. Fedora Sway Atomic 45), then:

```bash
sudo bootc switch ghcr.io/markus-peter/valhalla-hyprland-tuxedo:latest
systemctl reboot
```

At the login screen choose **Valhalla (Hyprland)** – not the plain "Hyprland" entries. On your first login it adds Omarchy's config to your home folder (users created before switching never got it from `/etc/skel`); existing files are kept, and a non-Omarchy Hyprland config is saved as `hyprland.lua.before-valhalla.*`. Then Omarchy's first-run setup runs (theme, folders) – give it a few seconds.

Roll back any time: `sudo bootc rollback` (or pick the previous entry in the boot menu).

> The GitHub package (`ghcr.io/…/valhalla-hyprland-tuxedo`) must be **public** for `bootc switch` to work without a login: GitHub → your profile → Packages → valhalla-hyprland-tuxedo → Package settings → Change visibility.

Secure Boot must be off (the TUXEDO modules aren't signed with a trusted key).

## Something broken?

- `valhalla-doctor` – checks terminal, browser, keybindings, menu, dock, the running session and lists what's broken
- `valhalla-debug` – writes one text file with all relevant logs (works from a text console, Ctrl+Alt+F3)
- **Claude Code in the system**: Menu → Install → AI → CLI → Claude Code (or `valhalla-install-ai-cli claude`, also from a text console). Clone this repo and start `claude` in it – `CLAUDE.md` gives it the full context.

## Apps

- **App Store**: Bazaar (Flathub) is installed on the first boot with network; also Menu → Install → App Store, and in the dock.
- Menu → Install has Flatpak entries for common apps (browsers, VS Code, Zed, Signal, Slack …). Steam is part of the image (native RPM).
- Chromium is built in (Omarchy's web apps need it); Claude is available as a web app.

## Known gaps (stage 1)

- Login screen is SDDM with a theme in Valhalla's colours, not Omarchy's own login/boot splash (that one knows only one user and one session).
- Omarchy menu entries that install apps or use Arch tools (pacman, AUR, Limine, Snapper) don't work here.
- The terminal shell is Fedora's `.bashrc`, not Omarchy's.
- No apps beyond the essentials (foot, Nautilus, Chromium) – on purpose.

## Image signing (optional, same as Valhalla-COSMIC)

```bash
cosign generate-key-pair
gh secret set SIGNING_SECRET < cosign.key
git add cosign.pub && git commit -m "Add cosign public key" && git push
```

## Credits

Desktop shell, configuration, themes and scripts: [Omarchy](https://github.com/omacom/omarchy) by DHH and contributors (MIT). Login screen: [sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) by Keyitdev (GPL-3.0-or-later). App launcher helper `uwsm-app`: [uwsm](https://github.com/Vladimir-csp/uwsm) (MIT). Titlebars: fork of Hypr Development's hyprbars (BSD-3-Clause) by the Omarchy team (MIT). Hyprland packages: COPR nett00n/hyprland.

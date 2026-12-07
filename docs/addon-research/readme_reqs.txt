=== 0xSero__omarchy-local-ai
## Install
```bash
omarchy plugin add https://github.com/0xSero/omarchy-local-ai --enable
```
Open Local AI in the bar and click **Set up Local AI**. A terminal opens and runs two of Omarchy's own commands; Local AI itself runs nothing as root, and adding or updating the plugin never runs setu
- `omarchy-setup-security-sudoless-docker`, Omarchy's Sudoless Docker: it explains what that means, asks you to confirm, then asks "Password for *you* to turn on Sudoless Docker for Local AI". This lo
- NVIDIA only: `omarchy-pkg-add nvidia-container-toolkit`, asking "Password for *you* to install NVIDIA container support for Local AI"; already installed, it asks nothing. The package describes your 
If Local AI 6.0-6.4 was ever set up on this machine, by any account, it left two polkit files for that account that let its programs get root without a password. Local AI stops while any are there: th
Setup ends by checking what the panel will show. Sharing a model on your tailnet needs you as Tailscale's operator; Omarchy's Tailscale install sets that, and setup tells you when it is not. After set
## Requirements
- Omarchy with the Quattro shell and its bar. Local AI calls Omarchy's own commands: `omarchy-setup-security-sudoless-docker`, `omarchy-pkg-add`, `omarchy-hw-nvidia`, `omarchy-launch-tui`, `omarchy-la
- Docker, `jq`, `curl`, `flock`, `sha256sum` and `sha1sum`.
- A supported GPU (below), or an x86-64 CPU with AVX2 and enough RAM for its recipe. NVIDIA needs the driver and `nvidia-smi`; setup adds the container toolkit. Docker 28 or later (Omarchy ships 29). 
- Optional: Tailscale, to share a model; a Hugging Face token in `~/.cache/huggingface/token`, used for downloads when it exists.
- Network access to `huggingface.co` (weights), `ghcr.io/sybil-solutions`, historical `ghcr.io/0xsero` pins, and `ghcr.io/ggml-org` (the engine and gateway images, pinned by digest), and `api.github.c
Qwen3.8-Flash-Next on one **Intel Arc Pro B70 32 GB** can keep its routed experts
and complete n-gram table in host RAM. This recipe needs **128 GB available RAM**
and **85.14 GB disk**, has a 64K context window, and does not require NVMe.
=== abort-retry-ignore__ff-drive
## Install
```sh
omarchy pkg add gvfs-dnssd rclone
omarchy plugin add https://github.com/abort-retry-ignore/ff-drive.git --enable
```
Then click the fruit icon on the bar and toggle it on. Nautilus gets a sidebar
bookmark named **iCloud Drive**. 
## Requirements
- [Omarchy](https://omarchy.org/) with third-party shell plugins
- `rclone` and `gvfs-dnssd` — installed by the command in [Install](#install)
- `nautilus-python` for emblems — included with a standard Omarchy install
Both packages come from the official repositories. This plugin never
downloads or executes remote installers.
=== akitaonrails__ai-usagebar
## Install
# needs GTK 3, WebKitGTK 4.1 (webkit2gtk-4.1), libsoup 3, and Node.js/npm
=== AksharP5__omarchy-radio-atlas
## Install
```bash
omarchy plugin add https://github.com/AksharP5/omarchy-radio-atlas.git --enable
```
Radio Atlas uses `bubblewrap`, `curl`, `iproute2`, `jq`, `mpv`, `python`,
`python-dbus`, `python-gobject`, `socat`, `coreutils`, and `util-linux`. These
packages ship with Omarchy, including `python-dbus` through `uwsm`. Radio Atlas
provides its own MPRIS controls and disables automatic mpv script loading for
this player instance.
Search pasting uses `wl-paste` from `wl-clipboard`. Track copying uses the shell's
clipboard directly.
=== AyushKr2003__omacale
## Requirements
- Omarchy, shell running
- `jq`
- Material Symbols Rounded font (installer adds it)
- `cava` (optional, visualiser)
## Install
```bash
git clone https://github.com/AyushKr2003/omacale.git
cd omacale
./install.sh
```
Update: `git pull && ./install.sh` (settings kept).
| Command | Purpose |
|---|---|
| `./uninstall.sh` | Restore previous bar |
| `scripts/omacale switch` | Switch to Omarchy's bar and back (`omarchy` / `omacale`, none toggles); both keep their settings |
| `scripts/omacale status` | Show what is installed |
=== badgetobytes__omartillery
## Install
```sh
omarchy plugin add https://github.com/badgetobytes/omartillery.git --enable
```
A ◥ appears in the centre of the bar. Update with
`omarchy plugin update fstander.omartillery` (close the game first) and remove
with `omarchy plugin remove fstander.omartillery`. No install hooks and no
network access; the plugin never starts a process, opens a file, or asks for a
password. Requires Omarchy 4 (Quattro); nothing is built at install time.
=== binoymanoj__pomodoro-omarchy
## 🚀 Installation
### 1. Install via Omarchy Plugin CLI
```bash
omarchy plugin add https://github.com/binoymanoj/pomodoro-omarchy.git --enable --yes
```
To update to the latest version at any time:
```bash
omarchy plugin update pomodoro-omarchy --yes
```
### 2. Manual Installation (Clone & Symlink)
```bash
git clone https://github.com/binoymanoj/pomodoro-omarchy.git ~/Codes/personal/pomodoro-omarchy
ln -sfn ~/Codes/personal/pomodoro-omarchy ~/.config/omarchy/plugins/pomodoro-omarchy
ln -sf ~/Codes/personal/pomodoro-omarchy/bin/omarchy-pomodoro ~/.local/bin/omarchy-pomodoro
omarchy-shell shell rescanPlugins
omarchy plugin enable pomodoro-omarchy
```
## 🗑️ Uninstallation
=== bobby-nicholas__omaland
## Install
```bash
omarchy plugin add https://github.com/bobby-nicholas/omaland.git --enable --yes
```
Open it from **SUPER+SPACE › Omaland**. No network access, no sudo.
To remove it, `omarchy plugin remove bobbynicholas.omaland --yes`. Your settings
stay — they are plain Lua in the files Hyprland already reads. Hit **Reset all**
first to undo them too.
=== brianblakely__omarchy-plugins
## Install
```bash
omarchy plugin add https://github.com/brianblakely/omarchy-plugins.git --enable --yes
```
Launch **Okomart** like any other application via `SUPER + SPACE`, or from the
terminal:
```bash
omarchy-shell shell summon b.okomart
```
## Uninstall
Remove Okomart and disable its shell entry:
```bash
omarchy plugin remove b.okomart
```
=== CaioNazario__island-omarchy
## Requirements
- **Omarchy 4** (Quickshell 0.3, Hyprland 0.56)
## Installation
```bash
omarchy plugin add https://github.com/CaioNazario/island-omarchy.git
omarchy plugin enable caionazario.island
```
That's all. There's no manual step for notifications: the Island starts as a bar only, and Omarchy's notifications and OSD keep working. The first time, a notification asks whether the Island should t
## Uninstalling
Remove the plugin, then bring back Omarchy's bar. If you let the Island take over notifications and the OSD, bring those back too (turn the switch off in the editor's **Settings** tab before removing 
```bash
omarchy plugin remove caionazario.island
omarchy plugin enable omarchy.bar
omarchy plugin enable omarchy.notifications
omarchy plugin enable omarchy.osd
```
If you turned on the shortcuts and gestures, delete the `dofile(...)` line you added to `~/.config/hypr/hyprland.lua`. For a source install, `./install.sh --uninstall` does all of this.
Your settings and state stay behind, in case you install it again. To remove them too:
=== cgranier__omarchy-capture-inbox
## Install
```bash
omarchy plugin add https://github.com/cgranier/omarchy-capture-inbox.git --enable
```
Then give yourself keys. Plugins cannot add keybindings, so add these to `~/.config/hypr/bindings.lua`
(the paths are where `omarchy plugin add` put the plugin):
```lua
local capture = os.getenv("HOME") .. "/.config/omarchy/plugins/cgranier.capture/bin/capture"
o.bind("SUPER + SHIFT + M", "Capture clipboard", capture .. " clip")
o.bind("SUPER + SHIFT + N", "Capture a note", capture .. " note")
o.bind("SUPER + CTRL + M", "Capture a screenshot", capture .. " shot")
```
## Uninstall
```bash
omarchy plugin remove cgranier.capture
rm -rf ~/.local/state/capture-inbox    # optional: queue and journal
rm -rf ~/.config/capture-inbox         # optional: the folder choice
```
=== clickety-clacks__vimarchy
## Install
```bash
omarchy plugin add https://github.com/clickety-clacks/vimarchy --enable
```
Add the static modal map and launcher to `~/.config/hypr/bindings.lua`:
```lua
local vimarchy = os.getenv("HOME") .. "/.config/omarchy/plugins/vimarchy/bin"
local hint_keys = "asdfghjklqwertyuiopzxcvbnm"
local function vimarchy_scale_bindings()
  hl.bind("CTRL + PLUS", hl.dsp.exec_cmd(vimarchy .. "/scale up"))
  hl.bind("CTRL + SHIFT + EQUAL", hl.dsp.exec_cmd(vimarchy .. "/scale up"))
## Requirements
- Omarchy Quattro
- Hyprland
- Omarchy Shell / Quickshell
- `hyprctl` and `jq` (included with Omarchy)
=== crmne__omarchy-hyprmoncfg
## Install
```sh
omarchy plugin add https://github.com/crmne/omarchy-hyprmoncfg.git --enable
```
If hyprmoncfg is missing, open the panel and choose **Install hyprmoncfg**. The panel closes before Omarchy opens its presented terminal, so the terminal can receive keyboard input at the password pro
```sh
if pacman -Q hyprmoncfg-bin >/dev/null 2>&1; then
  yay -S --needed --cleanafter hyprmoncfg-bin
elif pacman -Q hyprmoncfg >/dev/null 2>&1; then
  yay -S --needed --cleanafter hyprmoncfg
elif pacman -Q hyprmoncfg-git >/dev/null 2>&1; then
  yay -S --needed --cleanafter hyprmoncfg-git
## Requirements
- Omarchy Quattro with third-party shell plugins
- hyprmoncfg 1.24.0 or newer
### Fully uninstall hyprmoncfg
Stopping and removing the daemon is not required after `unmanage`. If you nevertheless want to remove hyprmoncfg completely, run the commands above and then:
```sh
=== crmne__omastats
## Install
```bash
omarchy plugin add https://github.com/crmne/omastats.git --enable
```
Or by hand: copy this directory to `~/.config/omarchy/plugins/crmne.omastats/`, then
`omarchy plugin enable crmne.omastats`.
## What it needs
The plugin runs one small sampler process that reads procfs and sysfs. Two
implementations ship with the same JSON protocol:
- `bin/omastats-sampler` — the Rust binary for x86-64, about 3 MB resident and 0.3% CPU.
- `bin/omastats-sampler-aarch64` — the Rust binary for ARM64 Linux, statically
  linked with musl so it does not need a particular glibc version.
  Both are built from `sampler/`. Their checksums, byte-for-byte reproducible
  builds, and signed GitHub attestations are documented in
  [BINARY_PROVENANCE.md](BINARY_PROVENANCE.md).
- `sampler.py` — a Python 3 fallback used whenever that binary is missing or
  cannot run here (another architecture, for instance). No third-party modules.
The service starts `/usr/bin/python3` in isolated mode with a cleared
=== danielxxomg__omarchy-duolingo
### 1. Install Plugin
```bash
omarchy plugin add https://github.com/danielxxomg/omarchy-duolingo --enable
```
=== Deca__omarchy-from-time-to-time
## Requirements
- Omarchy Quattro with the Quickshell-based Omarchy shell
- `bash`, GNU coreutils (`sha256sum`, `stat`, and `timeout`), and `pw-play` for transition alerts
- Freedesktop sound files for the default cues or custom readable sound paths
## Install
```sh
omarchy plugin add https://github.com/Deca/omarchy-from-time-to-time.git --enable
omarchy bar move io.github.deca.from-time-to-time --section center
```
Create a personal configuration without overwriting an existing one:
```sh
install -Dm600 -n \
  "$HOME/.config/omarchy/plugins/io.github.deca.from-time-to-time/timeline.example.json" \
  "$HOME/.config/omarchy/timeline.json"
```
=== Divanyx__omaoutlook
## Install
```bash
omarchy plugin add https://github.com/Divanyx/omaoutlook.git --enable
```
That is all. When the shell loads the plugin, it builds the Outlook window
(a small Qt program, a few seconds with `qmake6`) and installs it to
`~/.local/share/omaoutlook/bin/omaoutlook`, with a symlink in `~/.local/bin`,
desktop entries and an icon. A notification says when it is ready; then
click the Outlook icon in the bar (or run `omaoutlook`) and sign in.
The build needs `qt6-webengine`, `qt6-declarative`, `libnotify`, `jq` and
`base-devel`; a stock Omarchy has all but `qt6-webengine`. The plugin
installs no system packages itself: if one is missing, a notification names
=== ekkostech__omarchy-ombre
## Requirements
- **Omarchy 4**, whose Quickshell-based shell runs the plugin.
- **Aether 4 or newer** for moods. Omarchy installs Aether by default; if it's gone, `omarchy pkg add aether`.
- **Python Pillow** for wallpaper blur: `omarchy pkg add python-pillow`. Rendered copies are cached privately in `~/.cache/ombre/wallpaper-blur` (or `$XDG_CACHE_HOME/ombre/wallpaper-blur`).
- **Ghostty** for wallpapers: `omarchy install terminal ghostty`, then the one-time setup below.
Tints and themes need nothing else. Ombre checks for Aether and Ghostty
itself: the first-run notification and the picker's Moods and Wallpapers tabs
say what's missing and how to get it, and `ombre --check` lists it all.
## Install
```bash
omarchy plugin add https://github.com/ekkostech/omarchy-ombre.git --enable --yes
omarchy restart shell
```
The first time it loads, Ombre shows a notification about what it does
and whether wallpapers are ready. Click it to open the picker.
For wallpapers, use Ghostty and run the setup once. The **Set up Ghostty for
wallpapers** button in the picker's Wallpapers tab does the same as this:
```bash
=== evindor__keystroke
## Install
```sh
omarchy plugin add https://github.com/evindor/keystroke.git --enable
```
That is all. Enabling Keystroke makes it the menu: `Super+Space`, every `omarchy-menu` binding, `omarchy menu summon <route>`, and the `omarchy-menu-select`/`omarchy-menu-input` pickers all route to i
From a checkout, `bin/keystroke install` copies the tree into `~/.config/omarchy/plugins/evindor.keystroke` (no symlinks) and enables it; `bin/keystroke uninstall` reverses that.
Smart Match defaults to **Voice and text** with the small **2M** embedding model.
The first matching query fetches the model (8 MB, pinned digest) and starts the
compiled engine shipped with the plugin (a static x86_64 binary, rebuilt byte for
byte and attested in CI, see [docs/engine-provenance.md](docs/engine-provenance.md);
16 MiB resident, ready in tens of milliseconds). On another architecture `cargo` builds it once from
=== fasi96__omarchy-liquid-glass
## Requirements
- Dependencies: `hyprpm` (its own Arch package since Hyprland 0.56.2-4) and `base-devel cmake meson cpio pkgconf git`, all installed for you if missing, `python3`, `jq`, `chromium` for the tuner windo
- Omarchy with **Hyprland 0.56.2 or 0.57.0**. Those are the tested versions; others may not build yet.
- **foot** as your terminal (Omarchy's default). The glass shows through see-through windows, and Glass Tuner's terminal settings are for foot.
- A few minutes for `hyprpm` to build the plugin the first time. It asks for your password to install build tools and Hyprland headers.
## Install
**As an Omarchy plugin** (adds a glass button to your bar):
```bash
omarchy plugin add https://github.com/fasi96/omarchy-liquid-glass --enable
```
Click the new glass button on the bar. The first click opens a terminal that shows what Liquid Glass will change and asks before doing anything. After setup, the button opens Glass Tuner, and a right 
**Or with the script:**
```bash
git clone https://github.com/fasi96/omarchy-liquid-glass
cd omarchy-liquid-glass
## Uninstall
```bash
~/.local/share/omarchy-liquid-glass/uninstall.sh            # removes what it added; keeps your saved looks
=== fleveque__omarchy-quantic
## Install
1. **Install [quantic-cli](https://github.com/fleveque/quantic-cli) v0.1.1 and sign in.** The
   widget needs the `quantic` command. Put it in `~/.local/bin`, which Omarchy keeps on its shell's
   `PATH`, so the widget finds it with no setting. This plugin is reviewed with
   [v0.1.1](https://github.com/fleveque/quantic-cli/releases/tag/v0.1.1), so install that release
   and check it against the checksum here, not one you download with it. On x86-64:
   ```
   curl -fLO https://github.com/fleveque/quantic-cli/releases/download/v0.1.1/quantic_0.1.1_linux_amd64.tar.gz
   echo "0599bd1e4215421c244058fd850d13ff8fb08c0ace2b2a54c214c22099b4a420  quantic_0.1.1_linux_amd64.tar.gz" | sha256sum --check
   tar xzf quantic_0.1.1_linux_amd64.tar.gz quantic
   install -Dm755 quantic ~/.local/bin/quantic
   quantic auth login
   quantic status            # check it works
=== ForrestKnight__omarchy-key-promoter
## Install
```bash
omarchy plugin add https://github.com/ForrestKnight/omarchy-key-promoter.git --enable --yes
```
Or by hand: copy this directory to `~/.config/omarchy/plugins/fkcodes.key-promoter/`, then
```bash
omarchy-shell shell rescanPlugins
omarchy plugin enable fkcodes.key-promoter
```
## Dependencies and privileges
Nothing beyond a stock Omarchy install: `omarchy-menu-keybindings`, `hyprctl`, `jq`, `ps`,
`inotifywait` (inotify-tools, in Omarchy's base packages). No sudo, no network; the only
long-lived helper is one `inotifywait` watching a cgroup directory, see below. It never edits Hyprland or shell configuration; the only
config it touches is its own inline entry in `shell.json`, and only when you edit it.
=== freber__omarchy-sonos
## Install
```sh
omarchy plugin add https://github.com/freber/omarchy-sonos.git --enable
```
Needs `python3` (standard library only). Speakers are found automatically.
=== gfhdhytghd__hymission
## Installation
### Install on Omarchy
Hymission ships as an [Omarchy](https://omarchy.org/) shell plugin. Add and enable it with:
```sh
omarchy plugin add https://github.com/gfhdhytghd/hymission.git --enable
```
On first enable a terminal opens, installs any missing build dependencies with `pacman` (it asks for your password), and compiles the plugin against the Hyprland you are running. The build lives in `~
| Input | Action | Replaces Omarchy default |
| --- | --- | --- |
| `Super + Tab` | Mission Control | Next workspace |
| `Super + Shift + Tab` | Mission Control across all workspaces | Previous workspace |
| Three-finger vertical swipe | Open or close Mission Control | — |
### Install with `hyprpm`
`hyprpm` is the preferred user-facing install path in the Hyprland ecosystem.
```sh
hyprpm update
hyprpm add https://github.com/gfhdhytghd/hymission
hyprpm enable hymission
=== gfhdhytghd__HyprCapture
## Installation
### Install on Omarchy
HyprCapture ships as an [Omarchy](https://omarchy.org/) shell plugin. Add and enable it with:
```sh
omarchy plugin add https://github.com/gfhdhytghd/HyprCapture.git --enable
```
On first enable a terminal opens, installs any missing build dependencies with `pacman` (it asks for your password), and compiles the plugin and its helper against the Hyprland you are running. The bu
When the build finishes the plugin loads and these bindings are registered at runtime:
| Input | Action | Replaces Omarchy default |
| --- | --- | --- |
| `Print` | Select a target, then annotate | Screenshot |
### Dependencies
- Hyprland development headers for the exact Hyprland build you are running
- `cmake`
- `pkg-config`
- a C++23-capable compiler
- nlohmann-json
- OpenSSL libcrypto (OCR API SHA-256 and base64)
=== grichard99__omaproton-vpn
## Install
```bash
omarchy plugin add https://github.com/grichard99/omaproton-vpn --enable
```
Then click the Proton mark in your bar. The panel walks you through the rest:
1. **Install Proton VPN CLI**: one click; Omarchy opens a terminal and handles
   the install (that terminal asks for your password, since it's a system
   package).
2. **Sign in**: type your Proton username or email in the panel and press
   Enter. A terminal opens for your password and 2FA code, then closes.
3. **Turn on the Kill Switch**: the panel offers this once. Say yes.
4. **Connect**: the switch at the top, or pick a city below.
=== HANCORE-linux__OmaQ
## Install
```bash
omarchy plugin add https://github.com/HANCORE-linux/OmaQ.git --yes &&
~/.config/omarchy/plugins/hancore.omaq/install.sh --yes
```
`install.sh` installs dependencies, builds the helper, enables OmaQ in the bar, and creates the `omaq-connect` command. Pass `--section left` or `--section center` to change the bar section. Other Lin
If a successful install reports a current helper but OmaQ is still absent, refresh the shell:
```bash
omarchy restart shell
```
## Uninstall
```bash
~/.config/omarchy/plugins/hancore.omaq/scripts/uninstall-omaq.sh
```
It asks about each remaining OmaQ data directory, with No as the default; `--yes` keeps all data. It also removes the `omaq-connect` command. Dependency packages are never removed automatically.
<details>
<summary><strong>Project independence and lawful use</strong></summary>
OmaQ is general-purpose software intended for lawful use. This policy adds no restrictions to the open-source licenses.
=== HANCORE-linux__Shibumi-Shell
## Install
> [!IMPORTANT]
> Shibumi supports Omarchy Quattro only. Install the package or the release
> tag, never `main`.
### Uninstall
Remove all managed Shibumi plugins and restore the stock Omarchy bar:
```bash
shibumi-shell uninstall --yes && omarchy pkg drop shibumi-shell
```
For a source installation, run this from its checkout instead:
```bash
./scripts/shibumi-suite uninstall --yes
```
Do not run `omarchy pkg drop shibumi-shell` after a source uninstall: that
=== huacnlee__omamail
## Install
macOS (Apple silicon) and Linux (x86_64 and aarch64):
```sh
curl -fsSL https://huacnlee.github.io/omamail/install.sh | sh
```
Windows (x86_64), in PowerShell:
```powershell
irm https://huacnlee.github.io/omamail/install.ps1 | iex
```
The installer picks the latest release for your system and checks it against the release's `SHA256SUMS` before installing. It needs no administrator access, and it replaces Omamail 0.12 or earlier whi
=== huacnlee__omarchy-mihoro
## Requirements
- Omarchy
- The [mihoro CLI](https://github.com/spencerwooo/mihoro#installation)
=== jankeesvw__omarchy-herdr
## Installing it
```bash
omarchy plugin add https://github.com/jankeesvw/omarchy-herdr
omarchy plugin enable jankeesvw.herdr
omarchy bar move jankeesvw.herdr --section right
```
Needs `herdr` (or `hc`, for the desktop app alone), `jq` and `hyprctl` on `$PATH`. The last one is what pairs a
session with the window showing it; without Hyprland the list still works, but
every session looks like it has no window and a click opens a new one. `ss`
(from iproute2) is what the skull button uses to find the process behind a
session's socket, and a window is opened in `foot`, falling back to
`xdg-terminal-exec`. Listing saved SSH machines needs herdr 0.9.1 or newer on
both this machine and each of them; an older far end shows up with herdr's
=== jankeesvw__omarchy-notification-center
## Install
```bash
omarchy plugin add https://github.com/jankeesvw/omarchy-notification-center.git --enable
```
Written for and tested on Omarchy 4.6; the plugin does not load on 4.0. It needs `jq` and `inotifywait`, both of which Omarchy already has.
To open it from the keyboard, add a binding to `~/.config/hypr/bindings.lua`:
```lua
o.bind("SUPER + Delete", "Notification center", "omarchy-shell shell toggle jankeesvw.notification-center")
```
=== jankeesvw__omarchy-tesla
## Install
```bash
omarchy plugin add https://github.com/jankeesvw/omarchy-tesla.git --enable
```
Then give it a token. That is the whole of the setup, and it is worth a section
of its own.
The widget lands in the right section of the bar. Move it with
`omarchy bar move`, or from the bar's own settings panel.
=== jankeesvw__omarchy-time-machine
## Install
```bash
sudo pacman -S restic
omarchy plugin add https://github.com/jankeesvw/omarchy-time-machine
omarchy plugin enable jankeesvw.time-machine
omarchy bar move jankeesvw.time-machine --section right
```
[restic](https://restic.net) is the thing that does the actual copying. It's excellent, it's boring in the best way, and it's the only thing you need to install.
## Uninstalling
```bash
omarchy plugin remove jankeesvw.time-machine
```
That removes the widget and leaves your schedule, settings and backup password alone, because taking away a widget shouldn't take away your ability to open your backups. When you want those gone as we
```bash
systemctl --user disable --now 'omarchy-time-machine@*.timer'
rm -f ~/.config/systemd/user/omarchy-time-machine*
systemctl --user daemon-reload
rm -rf ~/.config/omarchy-time-machine        # settings and your backup password
=== javihuh__niku-calendar-omarchy
## Requirements
- Omarchy Quattro with the stock Omarchy shell.
- Python 3; the helper uses only the standard library.
- `yazi` and `xdg-terminal-exec` for the optional terminal file picker. A CSV
  path can still be entered manually when either command is unavailable.
- The built-in Omarchy notification service for ten-minute activity reminders.
The local schedule requires no elevated privileges, package manager, background
daemon, or network access. Canvas synchronization needs an Internet connection.
## Install
Install and enable the plugin with:
```bash
omarchy plugin add https://github.com/javihuh/niku-calendar-omarchy.git --enable
```
The widget defaults to the right section of the bar. Move it if desired:
```bash
omarchy bar move io.github.javihuh.schedule --section center
```
=== jondkinney__omapop
## Install
```bash
omarchy plugin add https://github.com/jondkinney/omapop.git
omarchy plugin enable io.github.jondkinney.omapop
```
The plugin lands disabled so you can read it first; enabling adds the bar icon
(right section) and starts the service. After changing plugin code, run
`omarchy restart shell` so the shell serves a fresh copy.
Requirements, all already part of Omarchy: Hyprland 0.56 or newer (the Lua
configuration API), Quickshell, `wl-clipboard`, `python3` with PyYAML, `jq`.
JavaScript extensions additionally need `deno` (preferred) or `nodejs`; without
one of them they are listed but disabled.
=== JustSpica__omaguard
## Requirements
- Omarchy 4.x (Quattro), where the bar is a Quickshell plugin
- `mullvad-vpn-daemon` — the CLI and daemon, without the Electron app
```bash
sudo pacman -S mullvad-vpn-daemon
sudo systemctl enable --now mullvad-daemon
```
No terminal login needed: the panel has a field for the account number.
## Install
```bash
omarchy plugin add https://github.com/JustSpica/omaguard.git --enable
```
Omarchy clones the repository into `~/.config/omarchy/plugins/io.github.justspica.omaguard/`,
validates the manifest before trusting it, and — with `--enable` — asks which bar
section to place the widget in and writes the entry for you.
Drop `--enable` to install without touching the bar, then place it later:
```bash
omarchy plugin enable io.github.justspica.omaguard --section right
=== KamradSmeshnyavy__omarchy-dotmatrix-bluetooth
## Install
```sh
omarchy plugin add https://github.com/KamradSmeshnyavy/omarchy-dotmatrix-bluetooth --enable
omarchy restart shell
```
`--enable` asks which bar section the widget goes into. Remove the stock `omarchy.bluetooth` widget from the bar if you
don't want both.
## Requirements
Omarchy 4 (Quattro) with its shell. Tested on Omarchy 4.0.6 with Quickshell 0.3.2.
- Nothing beyond Omarchy — the panel uses the same services as the stock one.
- Fonts: the DOT-MATRIX fonts (Doto, Space Grotesk, Space Mono) ship with the [Customizer](https://github.com/KamradSmeshnyavy/omarchy-customizer); without them
  the panel falls back to the Omarchy font.
## Uninstall
```sh
omarchy plugin remove kamradsmeshnyavy.bluetooth
omarchy restart shell
```
Put the stock `omarchy.bluetooth` widget back into the bar from the bar settings if you removed it.
=== KOUSTAV2409__omarchy-todo
## Install
Plugins run **unsandboxed** inside `omarchy-shell`. Read the source, then:
```bash
omarchy plugin add https://github.com/KOUSTAV2409/omarchy-todo.git --enable --yes
omarchy bar move iamkxyz.todo --section right
omarchy restart shell
```
One widget on the **right** is enough.
## Dependencies
| Need | Notes |
|------|--------|
| Omarchy | `omarchy-shell`, Foot, Hyprland |
| `gum` | Used by the Foot TUI (already common on Omarchy) |
| `cal` | Monday calendar in the TUI (`util-linux`) |
No package installer and no remote downloads. The plugin runs only as your user inside `omarchy-shell`.
=== LFDM-85__omarchy-vox-portrait
## Install
Requirements: Omarchy with the shell plugin system and a working local
Voxtype installation. Review the repository before enabling it: Omarchy
plugins run unsandboxed inside the long-lived shell process.
```sh
omarchy plugin add https://github.com/LFDM-85/omarchy-vox-portrait.git --enable
```
Then merge the following into `~/.config/voxtype/config.toml`. Replace
`your-user` with your Linux username. `output.post_process` supports one
command, so preserve or intentionally replace any existing command in that
section.
=== lijiawei0305-pixel__omarchy-mihomo-plugin
## Install
```sh
omarchy plugin add https://github.com/lijiawei0305-pixel/omarchy-mihomo-plugin.git --enable
omarchy bar move io.github.lijiawei0305-pixel.mihomo --section right
```
That clones the repo, validates `manifest.json`, and enables the plugin. Plugin
installation does not run an installer and does not ask for elevated privileges.
The plugin does not install Mihomo. Profile management is optional; first-time
setup can reuse a reachable core or start a plugin-owned service around an
already installed Mihomo binary.
## Dependencies
- `bash` and `curl` (used by `bin/mihomo-ctl` to talk to the core)
- A running [mihomo](https://github.com/MetaCubeX/mihomo) core with its
  external controller enabled (the default)
The plugin does not install Mihomo. Raw Config mode does not write your yaml;
managed profiles keep source YAML and generated runtime configuration
separately. It can switch **system proxy** (desktop + session environment) and
**TUN** from the Home page. Those two toggles are independent: turning one off
=== maajix__omarchy-spotlight
## Install
Requires **Omarchy 4 (Quattro)**. Core features use tools already included with Omarchy.
```bash
omarchy plugin add https://github.com/maajix/omarchy-spotlight.git --enable
```
On first run, Spotlight sets up **Alt+Space** when Hyprland reports that it is free and Spotlight has no shortcut yet. The setup tour appears on first open and lets you pick a different shortcut. Sear
Settings are grouped into **General** (shortcut and data), **Search** (sources, results, web and currency), **Appearance**, and **AI** (provider and artifact settings, including weather location).
Under **Appearance**, **Vertical position** moves the launcher from 0% (top) to 100% (bottom). **Horizontal position** moves it from 0% (left) to 100% (right). Both default to 50%. The search field st
**Card opacity** ranges from 0% (no tint) to 100% (solid) in 5-point steps and defaults to 60%. The equivalent setting in `spotlight.json` is `cardOpacity`, from `0.0` to `1.0`. Blur uses a card-shape
=== marselnenaj__omarchy-yubikey
### Requirements and compatibility
| Part | Requirements |
| --- | --- |
| PAM | Arch Linux, `pam-u2f`, Linux-PAM headers/C compiler for explicit fallback; FIDO2 key with a configured PIN for default PIN mode |
| Control center | Compatible Omarchy 4 plugin host, Python 3 and `omarchy-launch-terminal`; PAM/Keyring setup offers package installation after terminal confirmation; LUKS prerequisites are documente
| Shell plugins | Omarchy 4 with the Quickshell plugin host, `qs.Commons`, `qs.Ui`, authentication-clone support and the shell's PAM/Polkit modules |
| Rust helper | Linux, Rust/Cargo, libfido2, OpenSSL, libudev, pkg-config and Clang build tools; a FIDO2 key with `hmac-secret` |
| Keyring | GNOME Keyring on the user's session bus and an existing default collection |
| LUKS | Existing LUKS2 volume, known passphrase, FIDO2 `hmac-secret` key with PIN, cryptsetup/systemd/libfido2; boot guide targets reviewed mkinitcpio/Limine setups |
The source environment used Omarchy **4.0.6**, libfido2 **1.17.0** and pam-u2f
**1.4.0**. Other shell versions and security-key models are unqualified. A key
that works with PAM may lack the extension needed by the Rust helper. NFC and
other desktops are not qualified.
=== mryll__claudebar
## Requirements
- [Claude CLI](https://github.com/anthropics/claude-code). You must be logged in with the `claude` command.
- A Claude Pro or Max subscription.
- `curl`, `jq` and GNU `date`. These are standard on most Linux systems.
- [Waybar](https://github.com/Alexays/Waybar).
- A [Nerd Font](https://www.nerdfonts.com/) for the tooltip icons, and for the rules that line up its columns. Refer to [Tooltip font](#tooltip-font).
- Optional: [Font Awesome](https://fontawesome.com/) 7.2.0 or later, in OTF format, for the Claude brand icon.
## Installation
### Install the plugin
From the marketplace, or from this repository directly:
```bash
omarchy plugin add https://github.com/mryll/claudebar.git --enable
```
That clones the repository into `~/.config/omarchy/plugins/mryll.claudebar` and
validates the manifest before it is enabled. To remove it later:
`omarchy plugin remove mryll.claudebar`.
The plugin runs the `claudebar` CLI from your PATH, so install that too — from the AUR (`yay -S claudebar`) or with `make install PREFIX=~/.local`.
For development, link the working copy instead of cloning a second one:
=== mtolhuys__fathom
## Requirements
- Omarchy 4.0 or newer (Quattro: the Quickshell shell and its plugin system),
  with Quickshell 0.3 and Qt 6.9 or newer
- Hyprland 0.56 or newer, configured in Lua (Omarchy's default)
With a `hyprland.conf` instead of Lua, bind `Alt`+`Tab` and `Alt`+`Shift`+`Tab`
to the global shortcuts `fathom:next` and `fathom:previous` (for example
`bind = ALT, TAB, global, fathom:next`). The overlay commits when it sees `Alt`
released; a switch too quick for it to take the keyboard stays open until
`Enter` or `Escape`. The Lua snippet below does all of that for you.
## Install
1. Install the plugin and enable it:
   ```bash
   omarchy plugin add https://github.com/mtolhuys/fathom --enable
   ```
   `--enable` loads the overlay but leaves `Alt`+`Tab` where it was until
   step 2.
2. Give `Alt`+`Tab` to Fathom. Add this block at the end of
   `~/.config/hypr/bindings.lua`:
=== Murali-lns__omarchy-task-manager
## Requirements
- Omarchy Quattro, with the Omarchy shell running.
- Python 3 at `/usr/bin/python3`.
- Optional: `/usr/bin/nvidia-smi`, used only when an NVIDIA card does not publish a sysfs busy percent. AMD and Intel cards are read from local sysfs without it.
- Optional: Hyprland's `hyprctl`, used only to attach window titles. The process list still works without it.
No extra packages are required. This repository has no install script and makes no network calls.
## Install
```bash
omarchy plugin add https://github.com/Murali-lns/omarchy-task-manager.git --enable
```
The standard Omarchy plugin command clones and validates the repository. It runs with ordinary user permissions.
## External dependencies
None beyond Omarchy and Python 3. `nvidia-smi` and `hyprctl` are optional local tools and are used only when they are already installed.
=== netmojo-systems__omdrop-plugin
## Requirements
Omdrop needs a radio backend: the package that gives this computer an `awdl0` interface for AWDL, the Wi-Fi link AirDrop runs on. Install one of these:
- **Apple Silicon Macs with Broadcom Wi-Fi (M1 and M2)**: [omdrop-awdl](https://github.com/netmojo-systems/omdrop-awdl), a `brcmfmac` driver that uses the AWDL built into the Wi-Fi firmware. The plugi
- **Intel MacBooks with Broadcom BCM4360 Wi-Fi (2013–2017)**: [omdrop-bcm4360](https://github.com/bydash-xyz/omdrop-bcm4360), which runs AWDL in software over Broadcom's `wl` driver. Install it before
- **PCs with other Wi-Fi cards**: omdrop-owl, from [Owly](https://github.com/t4t5/owly), which runs AWDL in software through Owly's radio service, `owlyd`. Install it before the plugin. Owly's [Suppor
The two packages conflict, so a computer has one or the other. [docs/radio-backend.md](docs/radio-backend.md) describes what a backend provides.
The bash and Python programs use `tomllib`, built into Python 3.11+, to read TOML configuration; omdrop-core doesn't. On Python 3.10, install `tomli` (`sudo apt install python3-tomli` on Debian/Ubuntu
[LocalSend](https://localsend.org), which ships with Omarchy, is an open alternative that needs its app on every device.
## Install
```bash
omarchy plugin add https://github.com/netmojo-systems/omdrop-plugin.git
```
Answer yes when it asks to enable the plugin. The icon, a triangle dropping into a box, appears on the right of the bar. To move it, run `omarchy bar move netmojo.omdrop --section center`.
On first use, the panel opens a terminal that asks for your password to:
- Install `python-libarchive-c` and `keyutils` from the official Arch repositories if they are missing. The bash and Python receiver unpacks transfers with the first and reads the cached identity from
- Add one firewall rule: TCP 8771 on `awdl0`, from IPv6 link-local addresses only.
`omdrop` is always the plugin's command, at `~/.local/bin/omdrop`. `omdrop setup` creates it, and so does the first `omdrop on`, including turning Omdrop on from the panel; to get it before either, ru
=== nixfred__infomarchy
### 🔵 Operations intelligence — *what changed, what needs you, what is healthy*
Three compact cards sit beneath the live sessions:
- **What Changed** fingerprints each active repository and highlights it until you inspect the newest state. It summarizes staged, untracked, test, addition/deletion, and commit data; expand a row to 
- **Next Actions** turns terminal state into a short reason and an exact control: **Answer**, **Resolve**, **Review**, **Resume**, or **Open Project**. Permission/approval prompts, conflicts, failures
- **Project Health** combines live agent count, branch, clean/dirty state, ahead/behind and conflicts, the last commit, and the newest GitHub Actions result when authenticated `gh` is available. Click
All three cards are independently removable. Drag their headers left or right to reorder them; they snap into place and the order persists. The layout compacts automatically when one or two cards are 
## Install
```bash
sudo pacman -S --needed bun   # the collector runs on bun; Omarchy does not ship it
omarchy plugin add https://github.com/nixfred/infomarchy.git --enable --yes
omarchy restart shell    # first time only: services load at shell start
```
If bun is missing the desk says so in red at the top and in the sessions card, and fills in on the next refresh after you install it — no restart needed.
The plugin declares itself as a clone of `omarchy.background`, so Omarchy hands it the wallpaper role. Your chosen wallpaper is still there — dimmed to 32% behind the glass — and `omarchy theme bg set
## Requirements
Omarchy Quattro with third-party shell plugin support, `bun` (**not** part of the Omarchy base install — `sudo pacman -S bun`), `iw`, `iproute2`, and `ping`. Optional: `nvidia-smi` (GPU row hides with
=== omacom__omapager
## Install
Check the [requirements](#requirements), choose one installation method in
step 1, then enable Omapager in step 2.
### 1. Install
## Requirements
- Omarchy with Quickshell 0.3.x and Hyprland.
- Python 3 for the helpers.
- Pillow, packaged as `python-pillow`, for remote website icons and sender-provided
  image files. Without it, sender files fall back to local theme icons.
- Bubblewrap, packaged as `bubblewrap`, is optional unless `requireSandbox` is on.
- `wl-clipboard` is recommended for sensitive clipboard handling.
- KDE Connect and its phone app are required for phone notifications and replies.
See [Security](#security) for icon-fetching and sandbox behaviour.
=== PatrickFanella__omarchy-superproductivity
### Requirements
- Omarchy with the shell plugin system.
- Super Productivity desktop app with its local REST API enabled.
- Python 3.10 or later.
- A direct REST API token environment override, or a private regular token file owned by your user with no group or world permissions. Mode `0600` is recommended.
The open action tries `hyprctl`, `gtk-launch`, and `xdg-open`, in that order.
### Install
Enable the local REST API in **Super Productivity → Settings → Misc**. Super Productivity creates the token file when you enable the API.
Install and enable the plugin:
```bash
omarchy plugin add https://github.com/subculture-collective/omarchy-superproductivity.git --enable
```
If the widget does not appear, refresh plugin discovery:
```bash
omarchy-shell shell rescanPlugins
```
=== paulsamoluk__Desktop_Controls
## Install
```bash
omarchy plugin add https://github.com/paulsamoluk/Desktop_Controls.git --enable
omarchy bar move psamoluk.desktop-controls --section right
```
(It lands in the section its manifest asks for; move it if you'd rather have it
elsewhere.)
Or by hand: clone into `~/.config/omarchy/plugins/psamoluk.desktop-controls`,
then `omarchy-shell shell rescanPlugins` and `omarchy plugin enable
psamoluk.desktop-controls`.
The plugin lands disabled so you can read the code before enabling it — it runs
## Requirements
Omarchy 4 (the Lua-config Hyprland, where `hyprctl eval` is the runtime config
path) on x86_64 or aarch64. Nothing else — the plugin calls `hyprctl` and `sh`
from the shell, no external packages.
## Dependencies, privileges and safety
Written out because the marketplace asks for it, and because a plugin runs
unsandboxed inside the long-lived `omarchy-shell` process.
=== PavelLizunov__omarchy-loadlet
## Install
Requires Omarchy Quattro, Linux x86_64, Git and Python 3. The sampler is included;
no compiler, make or first-run download is required.
```sh
omarchy plugin add https://github.com/PavelLizunov/omarchy-loadlet.git --enable
```
The plugin runs unsandboxed with your user permissions inside the existing shared
shell. Ordinary monitoring needs no root access and makes no runtime network
requests. Installation does not replace an existing plugin with the same ID.
[Binary source and reproducibility](docs/binary-provenance.md).
=== quanru__doubao-say
## Install on Mac
![Doubao Say native Mac setup](images/macos-setup-en.png)
Requires macOS 13 or later. Download the DMG for your processor: [Apple Silicon (Feishu)](https://www.feishu.cn/file/SsxxbrRnzok2nwxu4BwcdarpnHh) or [Intel (Feishu)](https://www.feishu.cn/file/TG7nbOA
Drag Doubao Say to Applications and open it. Allow microphone, Accessibility and Input Monitoring access, choose Doubao sign-in or your own Volcengine / Deepgram API key, and complete the local microp
Settings save automatically. Closing Settings keeps the app in the menu bar. Use Updates to check, download, verify, and install a compatible signed and notarized update. The [Mac guide](macos/README.
## Installation guide for AI agents
On macOS, follow [Install on Mac](#install-on-mac) and the [Mac guide](macos/README.zh-CN.md); the Linux package, evdev, and PipeWire steps below do not apply.
Use this section when a user asks you to install Doubao Say. The app and Omarchy
plugin run the same Doubao cloud engine. Choose **one** installation route; do not
install a local recognition engine or change another voice application's shortcuts.
1. **Inspect the machine and existing installation.** Run `uname -m`,
   `python3 --version`, `id -nG`, and `command -v omarchy`. Check
   `${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/md.lifeos.doubao-say`,
   `${XDG_DATA_HOME:-$HOME/.local/share}/doubao-say/app`, and the
   `doubao-say.desktop` launcher under the XDG applications directory. Reuse the
   existing route. A `bundle.json` plus `.doubao-managed.json` identifies an archive
   installation; a Git checkout uses the source route. Stop recording and disable
=== RadoslavMuntag__sporetify
## Requirements
- Omarchy 4 (Hyprland with the Quickshell-based shell).
- A Spotify Premium account.
- An x86-64 machine, or Rust installed to build the daemon yourself.
No Spotify developer app or client ID is needed.
## Install
```bash
omarchy plugin add https://github.com/RadoslavMuntag/sporetify.git --enable
~/.config/omarchy/plugins/namelessnovice.sporetify/scripts/setup.sh
omarchy restart shell
```
The first command adds the bar widget. Omarchy only copies a plugin's files,
so the second installs the rest: the daemon that plays the music
(`sporetifyd`, into `~/.local/bin`), two systemd user units that start it on
demand, and the `sporetify` command with a menu entry. It downloads the
daemon built for the plugin's version and installs it only if its SHA-256
matches the digest committed in this repository (`scripts/daemon.sha256`),
so a release changed after the fact is never installed. If there is no
=== RandintN__omarchy-plugin-downloads
## Quick Installation (One Command)
Clone the repository directly into your Omarchy plugins directory and run the automated installer:
```bash
git clone https://github.com/RandintN/omarchy-plugin-downloads.git ~/.config/omarchy/plugins/robson.downloads
~/.config/omarchy/plugins/robson.downloads/install.sh
```
The installer detects your environment, configures Bun, installs the binaries under `~/.local/bin` and `~/.local/share/omarchy/bin`, sets up the Native Messaging Host, enables the user Systemd service
---
=== Raulonastool__omarchy-clickwheel
## Install
```bash
omarchy plugin add https://github.com/Raulonastool/omarchy-clickwheel.git --enable --yes
omarchy restart shell
```
Then bind a key in `~/.config/hypr/bindings.lua`:
```lua
o.bind("SUPER + R", "Click wheel", "omarchy-shell shell toggle raulonastool.clickwheel '{}'")
```
`hyprctl reload` and press it.
## Requirements
- Omarchy 4.x (the `omarchy-shell` Quickshell plugin API)
- A Nerd Font for the default glyphs — Omarchy ships one
- `QtMultimedia` for the click, with a `pw-play` fallback
=== renefoster__athena-kanban
## Dependencies & Requirements
- **Omarchy Linux** (Quickshell compositor shell)
- **Hyprland** (for window rules and keybindings)
---
## Installation
### Manual Git Installation
```bash
git clone https://github.com/renefoster/athena-kanban \
  ~/.config/omarchy/plugins/renefoster.athena-kanban
omarchy plugin enable renefoster.athena-kanban
omarchy-restart-shell
```
=== robzolkos__omarchy-github
## Requirements
- Omarchy Quattro with shell plugin support
- [`gh`](https://cli.github.com/) on `PATH`
- [`jq`](https://jqlang.github.io/jq/)
- `flock` from util-linux; Omarchy includes it by default
- `sha256sum` from GNU coreutils; Omarchy includes it by default
- [`curl`](https://curl.se/); Omarchy includes it by default
- A Nerd Font; Omarchy includes one by default
Authenticate GitHub CLI before installing:
```bash
gh auth login
gh auth status
## Install
Install directly from GitHub and enable the widget:
```bash
omarchy plugin add https://github.com/robzolkos/omarchy-github.git --enable
```
The widget defaults to the right side of the bar. To choose its position interactively:
=== rosakodu__omarchy-dock
## 📦 Installation
Install and enable the dock with a single command:
```bash
omarchy plugin add https://github.com/rosakodu/omarchy-dock.git --enable
```
---
## 🗑️ Uninstallation
```bash
omarchy plugin remove rosakodu.dock
```
---
=== r-witz__omarchy-nothing-ear
## Install
```bash
omarchy plugin add https://github.com/r-witz/omarchy-nothing-ear --enable
omarchy bar move io.github.r-witz.nothing-ear
```
Pair the device through the normal Bluetooth panel first. The helper picks the
first connected device whose name contains `Nothing`, `Ear`, or `CMF`.
=== sanjuanjor__typist
## Install
Typist types through `ydotool`, which is not part of a stock Omarchy install
and needs its daemon running:
```sh
omarchy pkg add ydotool
systemctl --user enable --now ydotool.service
```
Then add the plugin:
```sh
omarchy plugin add https://github.com/sanjuanjor/typist.git --enable
```
## Dependencies
- `python3`
- `jq`
- `wl-paste` (from `wl-clipboard`)
- `ydotool`, with `ydotool.service` enabled (for keyboard injection in Wayland)
- `libxkbcommon` (to read the keyboard layout; already required by Hyprland)
- `systemd` (the worker runs as a transient user unit)
=== SirAllap__omarchy-solfa
## Requirements
- Omarchy with the shell plugin system (`omarchy plugin --help` works)
- A Chromium-family browser at one of the absolute paths Solfa
  looks for (`/usr/bin/chromium`, `/usr/bin/google-chrome-stable`,
  `/usr/bin/brave`, `/usr/bin/brave-browser`, `/usr/bin/vivaldi-stable`,
  `/usr/bin/microsoft-edge-stable`, or one under the matching `/opt/...`
  install), `/usr/bin/python3`, Hyprland and a `systemd --user` session.
## Install
```bash
omarchy plugin add https://github.com/sirallap/omarchy-solfa --enable
```
Update, or remove it again:
```bash
omarchy plugin update io.github.sirallap.solfa
omarchy plugin remove io.github.sirallap.solfa
```
Removing the plugin takes down, within about 30 seconds:
=== SirJul1337__omarchy-lock-explorer
## Install
```sh
omarchy plugin add https://github.com/SirJul1337/omarchy-lock-explorer.git --enable
omarchy-shell lock explore
```
## Install details
The shell loads this service a moment before it unloads the stock one, and the `lock` IPC target
moves over once the stock one is gone, within a few seconds. If `omarchy-shell lock explore`
still answers `Function not found` after that, run `omarchy restart shell`.
This replaces the built-in `omarchy.lock` service (the manifest has `clonedFrom: omarchy.lock`
so the shell swaps them and everything that locks the screen keeps working). To go back to the
stock lock screen, see [Remove](#remove): Omarchy does not always switch its own one back on.
## Dependencies
The video features — the clip designs (Storm, Eyes, River and your own), the Motion design and
the unlock clip — need `qt6-multimedia`, which stock Omarchy does not install. Without it they
are simply disabled and everything else works (see Troubleshooting). Beyond that, nothing
outside Omarchy 4 itself, except the Weather design, which runs `curl` to fetch
`https://wttr.in` (the same service and location file as the Omarchy weather widget). No other
=== stappmus__Omarchy-Spotify
## Install
```bash
omarchy plugin add https://github.com/stappmus/Omarchy-Spotify.git --enable
```
Requires Omarchy 4 and a personal Spotify Premium account.
=== surfacedP__omarchy-xmb-menu
## Requirements
- Omarchy 4 / Quattro with the Quickshell plugin system
- No third-party packages or services
The plugin reads Omarchy's existing menu definitions and uses the commands and
application data already provided by the system. If Omarchy does not inject an
app library into a third-party menu, XMB loads the host's `qs.services.AppLibrary`
as a fallback. This preserves Omarchy's app filtering, icon lookup, and launch
feedback, but depends on that internal host module remaining available.
## Install
```bash
omarchy plugin add https://github.com/surfacedP/omarchy-xmb-menu.git --enable
```
Enabling the plugin routes the existing Omarchy menu shortcut to the XMB
interface. The packaged menu is not modified.
=== tahadx__reel
## Requirements
- Omarchy with the Quattro shell (`omarchy-shell`).
- `gpu-screen-recorder` (recommended) or `wf-recorder`, and `ffmpeg` (which
  provides `ffprobe`). Without `gpu-screen-recorder`, Reel records with
  `wf-recorder` on the CPU: pause, portal capture, and resolution limits are
  unavailable on that path.
- Omarchy's `omarchy-capture-region` picker and `slurp` for selection.
- `grim` for still previews.
- `mpv` for history playback and the webcam overlay.
- `wl-clipboard` for the history path-copy action and bounded pastes in the
  name fields.
- LocalSend for sharing takes through `omarchy share`.
- Optional: `omacut` for cutting takes.
- Linux x86_64 for the prebuilt engine. Other architectures must build from
## Install
```sh
omarchy plugin add https://github.com/tahadx/reel --enable
```
=== tahayvr__postcard
## Install
```sh
omarchy plugin add https://github.com/tahayvr/postcard.git --enable
```
Update it with `omarchy plugin update tahayvr.postcard`
Remove it with `omarchy plugin remove tahayvr.postcard`,
or `omarchy plugin disable tahayvr.postcard` to keep it installed but off.
Plugins run as unsandboxed code inside your shell process. Read the source
before you enable it.
## Dependencies
All of these ship with Omarchy:
- `omarchy`
- `bat`
- `imagemagick`
- `tesseract`
- `wl-clipboard`
- `python-gobject`
- `xdg-desktop-portal`
=== thisisgm__omarchy-pods
## Requirements
- **The daemon in [`daemon/`](daemon/), built and running.** It ships in this
  repository because nothing packaged will do: upstream librepods and every AUR
  package built from it carry no state file, no `status` verb, none of the
  `ca:`, `onebud:` or `adaptive:` verbs, and a model map that stops before
  AirPods Pro 3, so the panel would stay hidden forever. The copy here carries
  every model number Apple lists as of August 2026, up to the 2026 AirPods
  Max 2, and what each of those models can actually do. See [daemon/UPSTREAM.md](daemon/UPSTREAM.md)
  for what it is, who wrote it and what was changed. `omarchy plugin add` only
  clones the plugin; `setup` builds the daemon.
- AirPods paired to the machine through the usual Bluetooth flow.
## Install
```bash
omarchy plugin add https://github.com/thisisgm/omarchy-pods --enable
~/.config/omarchy/plugins/io.github.thisisgm.omapods/setup
```
`--enable` already places the widget on the right of the bar. The
[marketplace listing](https://omarchyplugins.com/plugin.html?id=io.github.thisisgm.omapods)
=== tornikegomareli__omarchy-spaces
## Know when your agent needs you
Terminals running Claude Code get a badge: a spinner while the agent works, a pulsing `!` when it needs your input, and a check mark when it is done. A workspace with an agent waiting on you pulses to
<p align="center">
  <img src=".github/assets/film-agent.png" width="100%" alt="A terminal icon on workspace 4 with an orange exclamation badge: the agent needs input" />
</p>
To turn it on, add these hooks to `~/.claude/settings.json`:
```json
{
  "hooks": {
    "UserPromptSubmit": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/tornikegomareli.spaces/hooks/claude-hook working", "async": true }] }],
    "PostToolUse": [{ "hooks": [{ "type": "command", "command": "~/.config/omarchy/plugins/tornikegomareli.spaces/hooks/claude-hook working", "async": true }] }],
## Install
```sh
omarchy plugin add https://github.com/tornikegomareli/omarchy-spaces.git --enable
omarchy plugin disable omarchy.workspaces   # optional: replace the built-in switcher
```
Requirements:
- Omarchy 4 with the Quickshell bar (Hyprland 0.56 or newer)
=== twiking__omasettings
## Install
```sh
omarchy plugin add https://github.com/twiking/omasettings.git --enable
```
## Requirements
| Tool                         | Needed for                                            |
| ---------------------------- | ----------------------------------------------------- |
| `jq`                         | Everything, it does every read and write              |
| `pactl`                      | Audio                                                 |
| `nmcli`                      | Network                                               |
| `bluetoothctl`               | Bluetooth                                             |
| `upower`, `powerprofilesctl` | Power                                                 |
| `timedatectl`                | Date & Time                                           |
| `tmux`, `nvim`, `herdr`      | Their own pages under Applications                    |
| `xkbcli`                     | Checking a keyboard layout compiles before writing it |
Only `jq` is required. A page whose tool is missing says so instead of failing.
Nothing here needs root, and nothing is installed on your behalf.
=== typecraft-dev__oma-cast
## Install
Requires Omarchy 4 (Hyprland 0.56+, `omarchy-shell`). Install it from the
[Omarchy plugin marketplace](https://omarchyplugins.com/plugin.html?id=typecraft.omacast), or with:
```sh
omarchy plugin add https://github.com/typecraft-dev/oma-cast --enable
~/.config/omarchy/plugins/typecraft.omacast/bin/omacast install   # link the omacast CLI into ~/.local/bin
omacast setup hyprland                                              # bind Alt+Space
omacast doctor                                                      # check everything is wired up
```
Press **Alt+Space**. Super+Space stays the Omarchy menu.
`omacast setup hyprland` lists what it will change and asks before changing it. It writes
### Dependencies and network access
omacast needs only what Omarchy ships: `omarchy-shell` (Quickshell), Hyprland, bash, `jq` and `socat`.
It adds no packages and no background services.
- **Superwhisper recording indicator.** When `python3` with PyGObject is installed, the
  plugin runs `services/superwhisper-frame.py` alongside the shell. While the launcher is open it tells
  [Superwhisper](https://superwhisper.com) where the card is over the session bus
  (`com.superwhisper.ShellOverlay`), so Superwhisper's recording glow or pill draws on the launcher instead
=== uBruckhaus__omarchy-ai-agents-map
## Install
```sh
omarchy plugin add https://github.com/uBruckhaus/omarchy-ai-agents-map.git --enable
```
A robot button appears in the bar. On the first open AI Agents Map asks whether to add itself to
Omarchy's app launcher (Super + Space); nothing is written there unless you say yes.
It is a normal app window: Hyprland tiles or floats it like any other, Alt+Tab and workspaces work,
and it stays open while you work in other windows. The bar button opens it, brings it to the front
(also from another workspace), or hides it when it is already in front. Closing the window hides it:
the program keeps running in the background and opens again at once. While an agent runs inside it,
closing (Super + Q) asks first: **Stop and close** (its local LLM then stops too and frees the
graphics card's memory) or **Keep running**. When AI Agents Map ends, the agents running in it end
with it.
## Installing local LLMs
Use a local LLM's card on the Providers column's page (**Expand**) (once installed, also its right-click menu on the map). Not installed (grey card): **Install…** downloads the official release
into a program folder you choose (one folder per version, a `current` link, the command in
`~/.local/bin`) and sets up a user service, so no password is needed; you also choose the model
folder (the one your other local LLMs use is suggested) and whether it starts at login. Installed
=== wesleycole__omarchy-google-drive
## Prerequisites
Before installing the plugin:
1. Install `rclone` and `fuse3` using your normal system package tooling.
2. Run `rclone config` in a terminal.
3. Create a **Google Drive** remote named `gdrive` and complete browser
   authentication.
4. Verify the remote:
```sh
rclone listremotes
rclone about gdrive:
```
## Install
```sh
omarchy plugin add https://github.com/wesleycole/omarchy-google-drive.git --enable
```
The widget appears in the right section of the bar. With `gdrive:` configured,
it mounts at `~/Google Drive` automatically by default. If rclone or the remote
is missing, the panel shows what is required and links back to these
=== wesleygrimes__omastorm
## Install
Omarchy 4 on x86_64 and aarch64.
```sh
omarchy plugin add https://github.com/wesleygrimes/omastorm.git --enable
```
That clones the plugin and asks which bar section to use. When the bar
loads the widget, it downloads the pinned engine from GitHub Releases, checks
its sha256, and installs it under `~/.local/share/omastorm/bin`. Configuration, remembered
view, and cached scans stay in Omastorm's own directories.
Optional: a Hyprland key to toggle the window. Add one line to
`~/.config/hypr/bindings.lua`. Omastorm never writes that file:
=== WhoIsCalebBrown__mic-effects
## Install
```bash
omarchy plugin add https://github.com/WhoIsCalebBrown/mic-effects.git --enable
```
The service builds its small C++ PipeWire daemon on first load. Omarchy already
ships the usual build tools; if any are missing, the log names the exact
packages and the command to install them:
```bash
cat ~/.cache/mic-effects/install.log
```
The runtime depends on `pipewire`; building requires `gcc`, `make`, and
=== x3me__omarchy-nexthop
## Install
```bash
omarchy plugin add https://github.com/x3me/omarchy-nexthop.git --enable
```
Requirements: `python3`, `ping`, `curl`, `ss`, `ip` and `git` (all present on
a stock Omarchy; `git` only serves the daily update check), `iw` for Wi-Fi
detail, `wl-copy` for Copy report, optionally `nmcli` for the metered flag
and `speedtest` (Ookla) for peak tests.
| Latency, by leg | Speed |
|---|---|
| ![Latency tab](docs/latency.png) | ![Speed tab](docs/speed.png) |
=== Yakumy__Station
## Install, Update, Uninstall
To install Station:
```bash
omarchy plugin add https://github.com/Yakumy/Station.git --enable
```
To update Station:
```bash
omarchy plugin update yakumy.station
omarchy restart shell
```

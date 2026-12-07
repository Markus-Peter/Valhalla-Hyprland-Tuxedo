#!/usr/bin/bash
# Hyprland + everything Omarchy's desktop shell needs at runtime.
# Deliberately lean: apps come later, once the desktop looks right.
set -euxo pipefail

NOKERNEL=(--exclude=kernel --exclude=kernel-core --exclude='kernel-modules*')

# --- Hyprland: exactly the build the titlebar plugin was compiled against ----
HYPR_NEVRA=$(cat /titlebars/hyprland.nevra)
echo "Installing ${HYPR_NEVRA}"
dnf5 -y install "${NOKERNEL[@]}" "${HYPR_NEVRA}"
test "$(rpm -q hyprland)" = "${HYPR_NEVRA}"

# Titlebar plugin from the build stage
cp -a /titlebars/root/. /
PLUGIN=/usr/lib/omarchy-hyprland-titlebars/titlebars.so
ldd "${PLUGIN}" > /tmp/titlebars-ldd.txt
if grep -q 'not found' /tmp/titlebars-ldd.txt; then
    cat /tmp/titlebars-ldd.txt
    echo "::error::titlebars.so has unresolved libraries"
    exit 1
fi
bash "${CTX}/build_files/component.sh" hyprland-titlebars /usr/lib/omarchy-hyprland-titlebars

# --- Core: the build fails if any of these can't be installed -----------------
dnf5 -y install "${NOKERNEL[@]}" \
    uwsm \
    xdg-desktop-portal-hyprland \
    xdg-desktop-portal-gtk \
    sddm \
    foot \
    jq perl lua git curl socat inotify-tools \
    libnotify \
    wl-clipboard \
    brightnessctl \
    gnome-keyring \
    polkit \
    python3 python3-gobject \
    qt6-qtbase qt6-qtbase-gui qt6-qtwayland qt6-qtsvg qt6-qtdeclarative \
    jemalloc pipewire-libs polkit-libs pam libdrm mesa-libgbm mesa-libEGL libxcb glib2 \
    fontconfig

# Power profiles: the base image's tuned-ppd provides the power-profiles-daemon
# D-Bus API Omarchy talks to, so power-profiles-daemon itself is not installed
# (the two conflict). Omarchy's scripts (omarchy-powerprofiles-*) also call its
# CLI, powerprofilesctl: a plain D-Bus client (Python + GObject) that works with
# tuned-ppd, so only that one file is taken from Fedora's package.
PPD_TMP=$(mktemp -d)
dnf5 download -y --destdir "${PPD_TMP}" power-profiles-daemon
(cd "${PPD_TMP}" && rpm2cpio power-profiles-daemon-*.rpm | cpio -id --quiet ./usr/bin/powerprofilesctl)
install -Dm755 "${PPD_TMP}/usr/bin/powerprofilesctl" /usr/bin/powerprofilesctl
rm -rf "${PPD_TMP}"
head -1 /usr/bin/powerprofilesctl > /tmp/ppd-shebang.txt
grep -qx '#!/usr/bin/python3' /tmp/ppd-shebang.txt

# --- uwsm-app: the launcher Omarchy starts EVERY app with ---------------------
# (terminal, dock, app grid, web apps: `uwsm-app -- <command>`). It is part of
# uwsm, but an optional one: Arch ships it, the COPR package doesn't. Without it
# nothing opens. Taken from uwsm's source at the exact version that's installed.
UWSM_VERSION=$(rpm -q --qf '%{VERSION}' uwsm)
if [[ ! -x /usr/bin/uwsm-app ]]; then
    if curl -fsSL -o /tmp/uwsm-app \
            "https://raw.githubusercontent.com/Vladimir-csp/uwsm/v${UWSM_VERSION}/scripts/uwsm-app.sh" &&
        grep -q 'wayland-wm-app-daemon' /tmp/uwsm-app; then
        install -Dm755 /tmp/uwsm-app /usr/bin/uwsm-app
        for link in uwsm-terminal uwsm-terminal-service uwsm-terminal-scope; do
            ln -sfn uwsm-app "/usr/bin/${link}"
        done
        echo "uwsm-app ${UWSM_VERSION} installed from uwsm's source"
    else
        # Same behaviour, a little slower per launch (starts Python each time)
        echo "::warning::uwsm-app.sh for uwsm ${UWSM_VERSION} not downloadable – installing the 'uwsm app' wrapper"
        printf '#!/bin/sh\nexec uwsm app "$@"\n' > /usr/bin/uwsm-app
        chmod 755 /usr/bin/uwsm-app
    fi
fi
test -x /usr/bin/uwsm-app
test -f /usr/lib/systemd/user/wayland-wm-app-daemon.service   # what uwsm-app talks to

# Other commands Omarchy can't do without, installed by the path it calls them
# at, so Fedora's package names don't matter (gtk-launch: dock + app grid;
# dbus-update-activation-environment: gives apps started by systemd the
# display). The audit step (70-audit.sh) fails the build if one is missing.
for helper in /usr/bin/gtk-launch /usr/bin/dbus-update-activation-environment /usr/bin/flock /usr/bin/setsid \
              /usr/bin/update-desktop-database /usr/bin/gtk-update-icon-cache /usr/bin/xdg-mime \
              /usr/bin/pactl /usr/bin/magick /usr/bin/gum /usr/bin/notify-send /usr/bin/busctl; do
    [[ -x ${helper} ]] || dnf5 -y install "${NOKERNEL[@]}" "${helper}" || echo "::warning::could not install ${helper}"
done

# --- Quickshell: Omarchy's build (commit + patches) from the build stage ------
# It uses Qt's private API, so the Qt here must be exactly the one it was built
# against.
rpm -q qt6-qtbase qt6-qtdeclarative qt6-qtwayland qt6-qtsvg | sed 's/\.[^.]*$//' > /tmp/qt-here.nevra
if ! diff -u /quickshell/qt.nevra /tmp/qt-here.nevra; then
    echo "::error::Qt in the image differs from the Qt Quickshell was built against (see diff above)"
    exit 1
fi
cp -a /quickshell/root/. /
: > /tmp/qs-ldd.txt
for f in /usr/bin/quickshell $(find /usr/lib64/qt6/qml/Quickshell -name '*.so'); do
    ldd "${f}" | sed "s|^|${f}: |" >> /tmp/qs-ldd.txt
done
if grep 'not found' /tmp/qs-ldd.txt; then
    echo "::error::Quickshell has unresolved libraries (above)"
    exit 1
fi
/usr/bin/quickshell --version || true
bash "${CTX}/build_files/component.sh" quickshell /usr/lib64/qt6/qml/Quickshell

# --- Nice to have: whatever is unavailable on Fedora is skipped --------------
# (Omarchy calls these from its menus, bar and keybindings.)
# --skip-broken: a package that conflicts with the base image is left out
# instead of failing the build.
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False --skip-unavailable --skip-broken \
    hyprpicker hyprsunset hyprland-guiutils hyprlock hypridle hyprpolkitagent \
    xdg-terminal-exec gum \
    grim slurp wtype satty cliphist \
    tesseract tesseract-langpack-deu tesseract-langpack-eng zbar wf-recorder gpu-screen-recorder \
    gh fwupd \
    playerctl pamixer pavucontrol \
    upower \
    bluez bluez-tools \
    btop fastfetch bat eza fd-find ripgrep fzf zoxide tmux \
    nautilus gvfs-mtp gvfs-smb gvfs-nfs udisks2 \
    ImageMagick ffmpegthumbnailer \
    qt6-qtmultimedia qt6-qtimageformats qt6-qt5compat \
    adwaita-cursor-theme adwaita-icon-theme \
    google-noto-emoji-fonts fontawesome-fonts-all jetbrains-mono-fonts-all \
    xdg-user-dirs xdg-utils plocate ddcutil \
    chromium

# xdg-terminal-exec picks the terminal for Omarchy's TERMINAL. If Fedora has
# no package for it, a minimal stand-in that opens foot.
if ! command -v xdg-terminal-exec >/dev/null; then
    echo "::warning::xdg-terminal-exec not packaged – installing a foot wrapper"
    cat > /usr/bin/xdg-terminal-exec <<'EOF'
#!/usr/bin/bash
# Valhalla stand-in for xdg-terminal-exec: always opens foot.
[[ ${1:-} == --app-id=* ]] && { app_id=${1#--app-id=}; shift; exec foot --app-id="${app_id}" "$@"; }
exec foot "$@"
EOF
    chmod 755 /usr/bin/xdg-terminal-exec
fi

# Report which nice-to-have commands are still missing (informational)
for cmd in gum hyprpicker hyprsunset grim slurp satty cliphist playerctl btop \
           fastfetch eza zoxide starship nautilus chromium-browser magick; do
    command -v "${cmd}" >/dev/null || echo "::notice::not available: ${cmd}"
done

# --- Editors: VS Code (repo added in 00-repos.sh) + Neovim -------------------
# Neovim is Omarchy's fallback editor (omarchy-launch-editor: Plain, which is
# Arch-only, else nvim); without it "edit config" entries and $EDITOR fail.
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False code neovim
test -x /usr/bin/code
test -f /usr/share/applications/com.microsoft.VSCode.desktop
test -x /usr/bin/nvim

# --- Desktop & apps (taken over from Valhalla-COSMIC's list) -----------------
# Must-haves: installed strictly, a renamed package fails the build.
APPS=(
    # Nautilus previews: images, PDFs, e-books (videos/Office already covered)
    glycin-thumbnailer papers-thumbnailer gnome-epub-thumbnailer
    # Nautilus: iPhone/iPad (afc) and cameras (gphoto2)
    gvfs-afc gvfs-gphoto2
    # Disks (format USB sticks/SD cards), Fedora Media Writer (USB installers)
    gnome-disk-utility mediawriter
    # Firewall settings (firewalld's own GUI; the firewall itself is in the base)
    firewall-config
    # Distrobox: CLIs in containers (the way CLAUDE.md names for layer 3)
    distrobox
    # Logitech receivers/devices (solaar-udev: the device permissions)
    solaar solaar-udev
    # Dropbox (RPM Fusion nonfree; the daemon downloads itself on first start)
    nautilus-dropbox
    # Cascadia Code, plain and as Nerd Font
    cascadia-code-fonts cascadia-code-nf-fonts
    # Viewers for Omarchy's file defaults (its own Omaview is Arch-only):
    # images, videos/music, PDFs (40-omarchy.sh points mimeapps.list at them)
    imv mpv papers
    # Input method + Omarchy's XCompose (omarchy-fcitx5.service only starts
    # when fcitx5 exists; the session already sets QT_IM_MODULE=fcitx)
    fcitx5 fcitx5-gtk fcitx5-qt fcitx5-qt6
    # WiFi QR code in the network panel (omarchy-network-qr)
    qrencode
    # vipsthumbnail: thumbnails for Omarchy's image pickers (omarchy-menu-images)
    vips-tools
)
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False "${APPS[@]}"
rpm -q "${APPS[@]}"
# Nautilus needs a thumbnailer per kind of file it previews
for mime in image/png application/pdf video/mp4; do
    grep -l "${mime}" /usr/share/thumbnailers/*.thumbnailer > /tmp/thumb-hit.txt
    test -s /tmp/thumb-hit.txt
done

# --- Omarchy addons: what community plugins and themes need ----------------
# From the addon research (80 marketplace plugins, 45 themes): the tools they
# call that the image didn't have yet. Installed strictly – each was checked
# against Fedora 45 by name.
ADDON_DEPS=(
    # Tier 1: mail/Spotify/Tesla widgets (openssl), dialogs (zenity), music
    # widgets + theme colours (cava), keyboard-layout readers (xkbcli)
    openssl zenity cava libxkbcommon-utils
    # Tier 2: SVG icons to PNG, Nautilus extensions (Google Drive folder),
    # dictation and mail plugins
    librsvg2-tools nautilus-python python3-evdev python3-cryptography
    # AI block: Node.js/npm (AI usage bars, npm-based agent CLIs), uv (Python
    # helper apps), numpy (audio and stats widgets)
    nodejs npm uv python3-numpy
    # Backup block: cloud drives (rclone), snapshot backups (restic)
    rclone restic
)
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False "${ADDON_DEPS[@]}"
for cmd in openssl zenity cava xkbcli rsvg-convert node npm uv rclone restic; do
    command -v "${cmd}" >/dev/null || { echo "::error::addon dependency missing after install: ${cmd}"; exit 1; }
done
python3 -c 'import evdev, cryptography, numpy'
test -d /usr/share/nautilus-python/extensions || install -d /usr/share/nautilus-python/extensions

rpm -q hyprland uwsm xdg-desktop-portal-hyprland sddm code neovim

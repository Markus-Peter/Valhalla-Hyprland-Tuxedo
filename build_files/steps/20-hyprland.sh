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
    quickshell \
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
    qt6-qtwayland qt6-qtsvg qt6-qtdeclarative \
    fontconfig

# Power profiles: the base image's tuned-ppd provides the power-profiles-daemon
# D-Bus API Omarchy talks to, so power-profiles-daemon itself is not installed
# (the two conflict).

# --- Nice to have: whatever is unavailable on Fedora is skipped --------------
# (Omarchy calls these from its menus, bar and keybindings.)
# --skip-broken: a package that conflicts with the base image is left out
# instead of failing the build.
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False --skip-unavailable --skip-broken \
    hyprpicker hyprsunset hyprland-guiutils hyprlock hypridle hyprpolkitagent \
    xdg-terminal-exec gum \
    grim slurp wtype satty cliphist \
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

rpm -q hyprland quickshell uwsm xdg-desktop-portal-hyprland sddm

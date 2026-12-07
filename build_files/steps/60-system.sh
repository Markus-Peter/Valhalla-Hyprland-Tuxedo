#!/usr/bin/bash
# System files, /opt relocation, login screen, services, signing policy, cleanup.
set -euxo pipefail

# --- Copy system_files into the image ---------------------------------------
cp -a "${CTX}/system_files/." /

# --- /opt → /usr/lib/opt ----------------------------------------------------
# On atomic systems /opt -> /var/opt, and /var is NOT updated by image updates.
# Move everything RPMs put there into /usr and link it back at boot.
if [[ -d /var/opt ]] && [[ -n "$(ls -A /var/opt)" ]]; then
    mkdir -p /usr/lib/opt
    echo "d /var/opt 0755 root root -" > /usr/lib/tmpfiles.d/valhalla-opt.conf
    for dir in /var/opt/*; do
        name=$(basename "${dir}")
        mv "${dir}" "/usr/lib/opt/${name}"
        echo "L+ /var/opt/${name} - - - - /usr/lib/opt/${name}" >> /usr/lib/tmpfiles.d/valhalla-opt.conf
    done
    cat /usr/lib/tmpfiles.d/valhalla-opt.conf
fi

# SELinux: label /usr/lib/opt exactly like /opt. Without this everything there
# is lib_t, and systemd may not start services from lib_t files (TCC's tccd).
dnf5 -y install --setopt=install_weak_deps=False policycoreutils-python-utils
semanage fcontext -a -e /opt /usr/lib/opt
TCCD=/usr/lib/opt/tuxedo-control-center/resources/dist/tuxedo-control-center/data/service/tccd
LABEL=$(matchpathcon -n "${TCCD}")
echo "tccd will be labelled: ${LABEL}"
if [[ "${LABEL}" == *":lib_t:"* ]]; then
    echo "::error::tccd would still be labelled lib_t – TCC service would not start"
    exit 1
fi

# --- Login screen -----------------------------------------------------------
bash "${CTX}/build_files/check-desktop.sh" full
# Fedora enables the display manager at install time (presets), not in the
# image. Systems that arrive via `bootc switch` would otherwise boot to a text
# console. Make it part of the image.
systemctl enable --force sddm.service
systemctl set-default graphical.target
ls -l /etc/systemd/system/display-manager.service
test -e /etc/systemd/system/display-manager.service

# "Valhalla (Hyprland)" is preselected at the very first login. SDDM has no
# setting for that – it preselects the last session from its state file – so
# seed that file where it doesn't exist yet (it remembers your choice after).
rm -f /etc/sddm.conf.d/10-valhalla.conf
install -d /usr/share/valhalla
cat > /usr/share/valhalla/sddm-state.conf <<'EOF'
[Last]
Session=/usr/share/wayland-sessions/valhalla-hyprland.desktop
EOF
echo 'C /var/lib/sddm/state.conf 0600 sddm sddm - /usr/share/valhalla/sddm-state.conf' \
    > /usr/lib/tmpfiles.d/valhalla-sddm.conf
test -f /usr/share/wayland-sessions/valhalla-hyprland.desktop
# Only "Valhalla (Hyprland)" (and Sway as a fallback) on the login screen: the
# plain Hyprland entries skip valhalla-session's setup. NoDisplay hides them
# from SDDM; uwsm can still start hyprland.desktop (it only refuses Hidden).
for session in /usr/share/wayland-sessions/hyprland*.desktop; do
    [[ -f ${session} ]] || continue
    grep -q '^NoDisplay=true' "${session}" || sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "${session}"
done
# uwsm starts the "hyprland.desktop" entry; the Hyprland package normally ships it
if [[ ! -f /usr/share/wayland-sessions/hyprland.desktop ]]; then
    echo "::warning::hyprland.desktop missing from the Hyprland package – adding one"
    ls /usr/share/wayland-sessions/
    printf '[Desktop Entry]\nName=Hyprland\nExec=Hyprland\nType=Application\nDesktopNames=Hyprland\nNoDisplay=true\n' \
        > /usr/share/wayland-sessions/hyprland.desktop
fi

# --- Keyboard: German by default ---------------------------------------------
# One place for console, login screen and Hyprland: Omarchy's Hyprland config
# reads XKBLAYOUT from /etc/vconsole.conf. Machines that already have their own
# layout (set by the installer or localectl) keep it – /etc changes made on the
# machine win over the image.
cat > /etc/vconsole.conf <<'EOF'
KEYMAP=de
XKBLAYOUT=de
EOF
install -d /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/00-keyboard.conf <<'EOF'
Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "de"
EndSection
EOF
# Sway (fallback session) doesn't read either of those
install -d /etc/sway/config.d
printf 'input type:keyboard xkb_layout de\n' > /etc/sway/config.d/10-valhalla-keyboard.conf

# --- Layer grouping for rechunking -----------------------------------------
if [[ -d /usr/lib/opt/tuxedo-control-center ]]; then
    bash "${CTX}/build_files/component.sh" tuxedo-control-center /usr/lib/opt/tuxedo-control-center
fi

# --- Services ---------------------------------------------------------------
systemctl enable tccd.service tccd-sleep.service
systemctl enable bluetooth.service 2>/dev/null || true
# Flathub + Bazaar (app store) on first boot with network
systemctl enable valhalla-flatpak-setup.service
# Stage 2: Docker starts on first use (socket), Tailscale's daemon runs (it does
# nothing until `tailscale up`), admins join the docker and libvirt groups.
# libvirt: Fedora's presets already enable the modular daemons (virtqemud etc.)
systemctl enable docker.socket
test -f /usr/lib/sysusers.d/valhalla-docker.conf   # docker group before docker.socket
systemctl enable tailscaled.service
chmod 0755 /usr/libexec/valhalla-groups
systemctl enable valhalla-groups.service
# Shutdown screen: the picture Omarchy would draw at a theme switch (Valhalla's
# override draws the Yggdrasil logo, the same for every theme), kept in the
# image so valhalla-shutdown-logo.service can refresh /var after an update.
omarchy-theme-set-splash-icon ffffff /usr/share/valhalla/branding/shutdown-icon.png
test -s /usr/share/valhalla/branding/shutdown-icon.png
systemctl enable valhalla-shutdown-logo.service
# Automatic updates: download + stage in the background, applied on the next
# reboot you choose (never reboots on its own)
if [[ -f /etc/rpm-ostreed.conf ]] && grep -qE '^#?AutomaticUpdatePolicy=' /etc/rpm-ostreed.conf; then
    sed -i -E 's/^#?AutomaticUpdatePolicy=.*/AutomaticUpdatePolicy=stage/' /etc/rpm-ostreed.conf
else
    printf '[Daemon]\nAutomaticUpdatePolicy=stage\n' > /etc/rpm-ostreed.conf
fi
systemctl enable rpm-ostreed-automatic.timer

# --- Image signature policy (only once cosign.pub is committed) -------------
IMAGE_VENDOR=${IMAGE_VENDOR,,}   # registry paths are lowercase
if [[ -f "${CTX}/cosign.pub" ]]; then
    install -Dm644 "${CTX}/cosign.pub" "/etc/pki/containers/${IMAGE_NAME}.pub"
    cat > "/etc/containers/registries.d/${IMAGE_NAME}.yaml" <<EOF
docker:
  ghcr.io/${IMAGE_VENDOR}/${IMAGE_NAME}:
    use-sigstore-attachments: true
EOF
    POLICY=/etc/containers/policy.json
    if [[ ! -f "${POLICY}" ]]; then
        if [[ -f /usr/share/containers/policy.json ]]; then
            cp /usr/share/containers/policy.json "${POLICY}"
        else
            echo '{"default":[{"type":"insecureAcceptAnything"}],"transports":{"docker":{}}}' > "${POLICY}"
        fi
    fi
    jq --arg img "ghcr.io/${IMAGE_VENDOR}/${IMAGE_NAME}" \
       --arg key "/etc/pki/containers/${IMAGE_NAME}.pub" \
       '.transports.docker[$img] = [{"type":"sigstoreSigned","keyPath":$key,"signedIdentity":{"type":"matchRepository"}}]' \
       "${POLICY}" > /tmp/policy.json
    mv /tmp/policy.json "${POLICY}"
else
    echo "::warning::cosign.pub not in repo – image signature policy not installed"
fi

# --- No Fedora logos ---------------------------------------------------------
# Fedora's trademark guidelines: a system derived from Fedora uses
# generic-logos (neutral artwork under the same file names) instead of
# fedora-logos. Plymouth and SDDM only need "system-logos", which both provide.
if rpm -q fedora-logos >/dev/null 2>&1; then
    dnf5 -y swap fedora-logos generic-logos
fi
rpm -q generic-logos
if rpm -q fedora-logos >/dev/null 2>&1; then
    echo "::error::fedora-logos is still installed"; exit 1
fi

# --- os-release branding ----------------------------------------------------
sed -i \
    -e 's/^VARIANT=.*/VARIANT="Valhalla Hyprland"/' \
    -e 's/^VARIANT_ID=.*/VARIANT_ID=valhalla-hyprland/' \
    /usr/lib/os-release
# The base image calls itself "Sway Atomic" in VERSION and PRETTY_NAME (shown
# by fastfetch, the boot menu, hostnamectl): say Valhalla there. NAME and ID
# stay Fedora, dnf and bootc rely on them. PRETTY_NAME (the boot menu entries)
# leads with Valhalla and says what it is based on – Fedora's trademark
# guidelines allow "based on Fedora", not presenting a remix as Fedora.
sed -i -E \
    -e 's/^PRETTY_NAME="Fedora Linux ([^ ]+) \((Sway Atomic|Sericea)\)"/PRETTY_NAME="Valhalla Hyprland \1 (based on Fedora)"/' \
    -e 's/\((Sway Atomic|Sericea)\)/(Valhalla Hyprland)/g' \
    -e 's/^LOGO=.*/LOGO=valhalla-logo/' \
    -e 's/^DEFAULT_HOSTNAME=.*/DEFAULT_HOSTNAME="valhalla"/' \
    -e 's#^HOME_URL=.*#HOME_URL="https://github.com/Markus-Peter/Valhalla-Hyprland-Tuxedo"#' \
    -e 's#^DOCUMENTATION_URL=.*#DOCUMENTATION_URL="https://github.com/Markus-Peter/Valhalla-Hyprland-Tuxedo"#' \
    -e 's#^BUG_REPORT_URL=.*#BUG_REPORT_URL="https://github.com/Markus-Peter/Valhalla-Hyprland-Tuxedo/issues"#' \
    /usr/lib/os-release
grep -q '^PRETTY_NAME="Valhalla Hyprland .* (based on Fedora)"$' /usr/lib/os-release
grep -q '^LOGO=valhalla-logo$' /usr/lib/os-release
grep -q '^DEFAULT_HOSTNAME="valhalla"$' /usr/lib/os-release
# The icon LOGO names (the Yggdrasil logo, for tools that show the OS logo)
install -Dm644 /usr/share/valhalla/branding/valhalla-logo.svg \
    /usr/share/icons/hicolor/scalable/apps/valhalla-logo.svg
grep -q '^ID=fedora$' /usr/lib/os-release
if grep -qiE 'sway|sericea' /usr/lib/os-release; then
    echo "::error::os-release still names Sway (above)"; grep -iE 'sway|sericea' /usr/lib/os-release; exit 1
fi

# --- Firewall ---------------------------------------------------------------
# firewalld (Fedora's) stays on. SSH is closed by default in every zone:
# Omarchy's SSHD setup opens it, rate limited, when you turn SSH on
# (valhalla-firewall, firewall-patch.py), and its removal closes it again.
systemctl enable firewalld.service
sed -i '/<service name="ssh"\/>/d' /usr/lib/firewalld/zones/*.xml
if grep -l '<service name="ssh"/>' /usr/lib/firewalld/zones/*.xml; then
    echo "::error::a firewalld zone still opens SSH (above)"; exit 1
fi
firewall-offline-cmd --check-config
grep -q 'valhalla-firewall ssh open' /usr/bin/omarchy-setup-security-sshd
grep -q 'valhalla-firewall ssh close' /usr/bin/omarchy-remove-security-sshd
grep -q 'flatpak install --user' /usr/bin/omarchy-install-service-sunshine
if grep -l 'sudo ufw' /usr/bin/omarchy-*; then
    echo "::error::Omarchy commands above still call ufw (Valhalla has firewalld)"; exit 1
fi

# --- Cleanup ----------------------------------------------------------------
dnf5 clean all
rm -rf /var/log/dnf5* /var/lib/dnf /tmp/* || true

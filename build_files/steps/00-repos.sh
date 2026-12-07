#!/usr/bin/bash
# Third-party repositories: Hyprland COPR, TUXEDO, VS Code, RPM Fusion, Docker CE,
# Tailscale
set -euxo pipefail

FEDORA=$(rpm -E %fedora)

# /opt is a symlink to /var/opt on atomic systems; RPMs that install into /opt
# (TCC) need the target to exist during the build. 60-system.sh moves
# everything to /usr/lib/opt afterwards.
mkdir -p /var/opt

# --- Hyprland (COPR nett00n/hyprland) ----------------------------------------
bash "${CTX}/build_files/hyprland-repo.sh"

# --- TUXEDO ------------------------------------------------------------------
# TUXEDO publishes one repo per Fedora release and is sometimes late with a new
# one. Use the newest release <= ours that actually exists.
TUX_VER=""
for v in $(seq "${FEDORA}" -1 $((FEDORA - 4))); do
    if curl -fsSL -o /dev/null "https://rpm.tuxedocomputers.com/fedora/${v}/x86_64/base/repodata/repomd.xml"; then
        TUX_VER="${v}"
        break
    fi
done
test -n "${TUX_VER}" || { echo "No TUXEDO repo found for Fedora ${FEDORA} or the 4 releases before it"; exit 1; }
echo "Using TUXEDO repo for Fedora ${TUX_VER}"

cat > /etc/yum.repos.d/tuxedo.repo <<EOF
[tuxedo]
name=TUXEDO Computers (Fedora ${TUX_VER})
baseurl=https://rpm.tuxedocomputers.com/fedora/${TUX_VER}/x86_64/base
enabled=1
gpgcheck=1
gpgkey=https://rpm.tuxedocomputers.com/fedora/${TUX_VER}/0x54840598.pub.asc
skip_if_unavailable=False
EOF

# --- Visual Studio Code (Microsoft) -------------------------------------------
# As an RPM, not the Flatpak: its terminal and extensions need the host's
# tools, and Omarchy's theme sync writes to ~/.config/Code.
cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

# --- RPM Fusion (codecs) -----------------------------------------------------
dnf5 -y install \
    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA}.noarch.rpm" \
    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA}.noarch.rpm"
dnf5 -y install rpmfusion-free-release-tainted

# --- Docker CE (stage 2: containers) -------------------------------------------
curl -fsSL https://download.docker.com/linux/fedora/docker-ce.repo -o /etc/yum.repos.d/docker-ce.repo
# Docker is sometimes late with a repo for a brand-new Fedora release; fall back
# to the previous release's packages if ours does not exist yet.
if ! curl -fsSL -o /dev/null "https://download.docker.com/linux/fedora/${FEDORA}/x86_64/stable/repodata/repomd.xml"; then
    echo "Docker CE repo for Fedora ${FEDORA} missing, using $((FEDORA - 1))"
    sed -i "s/\$releasever/$((FEDORA - 1))/g" /etc/yum.repos.d/docker-ce.repo
fi

# --- Tailscale (stage 2: mesh VPN) -------------------------------------------
curl -fsSL https://pkgs.tailscale.com/stable/fedora/tailscale.repo -o /etc/yum.repos.d/tailscale.repo

dnf5 -y makecache

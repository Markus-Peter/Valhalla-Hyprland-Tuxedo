#!/usr/bin/bash
# Stage 2: the software from Markus's package list ("Package List for agentic
# OS", rows decided "Keep") that the desktop build didn't have yet. Same names
# and sources as Valhalla-COSMIC (20-packages.sh, 40-github-apps.sh).
# Left out on purpose: ydotool (a root service that can type into any window;
# wtype is there for Handy and agents).
set -euxo pipefail

NOKERNEL=(--exclude=kernel --exclude=kernel-core --exclude='kernel-modules*')

rpm_mib() { rpm -qa --qf '%{SIZE}\n' | awk '{s += $1} END {printf "%d", s / 1048576}'; }
BEFORE_MIB=$(rpm_mib)
BEFORE_COUNT=$(rpm -qa | wc -l)

SOFTWARE=(
    # --- AI / agentic: local LLMs via Vulkan on the Radeon 880M, GPU monitor --
    llama-cpp onnxruntime vulkan-tools nvtop
    python3-pip git-lfs glow just

    # --- Coding tools: compilers (npm/pip packages with native parts), Git
    # passwords in the keyring, shell linting, per-project env, debugging ------
    gcc gcc-c++ make cmake
    git-credential-libsecret
    ShellCheck
    direnv
    strace gdb
    sqlite

    # --- Containers & VMs: virt-manager with UEFI + TPM, ARM containers on
    # x86, VM disk conversion, Docker next to Podman ---------------------------
    virt-manager libvirt qemu-kvm edk2-ovmf swtpm virt-viewer virt-install virtiofsd
    qemu-user-static
    virt-v2v guestfs-tools
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    podman-tui podman-compose

    # --- Network & security: mesh VPN, VPN clients, TPM disk unlock, SMB ------
    tailscale
    wireguard-tools NetworkManager-openvpn NetworkManager-openconnect
    clevis-luks clevis-pin-tpm2 tpm2-tools
    samba-client

    # --- Hardware: I2C tools (monitor control), guest tools so the image and
    # its ISO can be tested inside a VM (clipboard, resize, shutdown) ----------
    i2c-tools
    open-vm-tools qemu-guest-agent spice-vdagent spice-webdavd

    # --- Printing: HP Color Laser ----------------------------------------------
    hplip
)

# Weak deps off, as everywhere in this image. --skip-unavailable: a renamed
# package must not kill the whole build; everything missing is listed below
# and the must-haves are checked strictly.
dnf5 -y install "${NOKERNEL[@]}" --setopt=install_weak_deps=False --skip-unavailable "${SOFTWARE[@]}"

MISSING=()
for p in "${SOFTWARE[@]}"; do
    rpm -q --whatprovides "${p}" >/dev/null 2>&1 || MISSING+=("${p}")
done
if ((${#MISSING[@]})); then
    echo "::warning::Stage-2 packages not installed: ${MISSING[*]}"
fi

# Must-haves: fail the build if one is missing
for p in docker-ce virt-manager libvirt qemu-kvm tailscale gcc gcc-c++ cmake; do
    rpm -q --whatprovides "${p}" >/dev/null
done
for cmd in docker virt-manager tailscale gcc g++ cmake; do
    command -v "${cmd}" >/dev/null || { echo "::error::stage-2 command missing after install: ${cmd}"; exit 1; }
done
test -f /usr/lib/systemd/system/docker.socket
test -f /usr/lib/systemd/system/tailscaled.service

# --- Apps that ship as RPMs in GitHub releases -------------------------------
# Not fatal: a renamed release file or a GitHub rate limit shouldn't cost a
# whole build. valhalla-doctor reports what is missing.
AUTH=()
if [[ -s /run/secrets/GITHUB_TOKEN ]]; then
    AUTH=(-H "Authorization: Bearer $(cat /run/secrets/GITHUB_TOKEN)")
fi
latest_asset() {
    # $1 = owner/repo, $2 = regex the asset URL must match
    curl -fsSL "${AUTH[@]}" "https://api.github.com/repos/$1/releases/latest" > /tmp/release.json || return 0
    grep -oE '"browser_download_url": *"[^"]+"' /tmp/release.json > /tmp/release-urls.txt || return 0
    cut -d'"' -f4 /tmp/release-urls.txt > /tmp/release-assets.txt
    grep -E "$2" /tmp/release-assets.txt > /tmp/release-match.txt || return 0
    head -n1 /tmp/release-match.txt
}
github_rpm() {
    # $1 = label, $2 = owner/repo, $3 = asset regex
    local url
    url=$(latest_asset "$2" "$3")
    if [[ -z ${url} ]]; then
        echo "::warning::$1: no RPM found in the latest release of $2 – not installed"
        return 0
    fi
    echo "$1: ${url}"
    dnf5 -y install "${NOKERNEL[@]}" "${url}" || echo "::warning::$1: install failed – not installed"
}
# Handy: offline speech-to-text (push-to-talk, types with wtype)
github_rpm "Handy" cjpais/Handy 'x86_64\.rpm$'
# Claude desktop (the official app, repackaged by claude-desktop-debian)
github_rpm "Claude desktop" aaddrick/claude-desktop-debian 'claude-desktop[^/]*x86_64\.rpm$'
rpm -qa > /tmp/rpm-all.txt
grep -iE '^(handy|claude-desktop)' /tmp/rpm-all.txt || echo "::warning::neither Handy nor Claude desktop is installed"

# --- What stage 2 cost (for docs/addon-research.md) --------------------------
AFTER_MIB=$(rpm_mib)
AFTER_COUNT=$(rpm -qa | wc -l)
echo "::notice::Stage 2: $((AFTER_COUNT - BEFORE_COUNT)) packages, $((AFTER_MIB - BEFORE_MIB)) MiB installed"

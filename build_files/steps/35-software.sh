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
    # --- AI / agentic: ONNX runtime, Vulkan tools, GPU monitor ----------------
    # llama-cpp is NOT here: Fedora builds it against ROCm, and installing it
    # pulled in 20 ROCm packages (4.8 GiB installed) – the stack Markus's list
    # drops ("Vulkan instead"). llama.cpp comes from upstream's Vulkan build
    # instead, further down.
    onnxruntime vulkan-tools nvtop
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

# AMD's ROCm compute stack stays out of the image (see llama-cpp above): a
# package that needs it is skipped (--skip-broken) and shows up in the list of
# missing packages below instead of dragging gigabytes in.
NOROCM=(--exclude='rocm*' --exclude='rocblas*' --exclude='rocsolver*' --exclude='rocsparse*'
        --exclude='rocrand*' --exclude='rocfft*' --exclude='hipblas*' --exclude='hipsolver*'
        --exclude='hipcc' --exclude='miopen*' --exclude='migraphx*')

# Weak deps off, as everywhere in this image. --skip-unavailable: a renamed
# package must not kill the whole build; everything missing is listed below
# and the must-haves are checked strictly.
dnf5 -y install "${NOKERNEL[@]}" "${NOROCM[@]}" --setopt=install_weak_deps=False \
    --skip-unavailable --skip-broken "${SOFTWARE[@]}"
rpm -qa 'rocm*' 'rocblas*' 'rocsolver*' 'hipblas*' > /tmp/rocm-installed.txt
if [[ -s /tmp/rocm-installed.txt ]]; then
    echo "::error::ROCm packages got into the image:"; cat /tmp/rocm-installed.txt; exit 1
fi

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
# shellcheck source=../versions.env
source "${CTX}/build_files/versions.env"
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
    dnf5 -y install "${NOKERNEL[@]}" "${NOROCM[@]}" "${url}" || echo "::warning::$1: install failed – not installed"
}
# Handy: offline speech-to-text (push-to-talk, types with wtype).
# Pinned version + checksum (versions.env), so fatal.
HANDY_RPM="/tmp/Handy-${HANDY_VERSION}-1.x86_64.rpm"
curl -fsSL --retry 3 "${AUTH[@]}" -o "${HANDY_RPM}" \
    "https://github.com/cjpais/Handy/releases/download/v${HANDY_VERSION}/Handy-${HANDY_VERSION}-1.x86_64.rpm"
echo "${HANDY_SHA256}  ${HANDY_RPM}" | sha256sum -c -
dnf5 -y install "${NOKERNEL[@]}" "${NOROCM[@]}" "${HANDY_RPM}"
rm -f "${HANDY_RPM}"
# Claude desktop (the official app, repackaged by claude-desktop-debian).
# The latest release, on purpose: it gets a new one every few days. Not fatal:
# a renamed release file or a GitHub rate limit shouldn't cost a whole build;
# valhalla-doctor reports it when missing.
github_rpm "Claude desktop" aaddrick/claude-desktop-debian 'claude-desktop[^/]*x86_64\.rpm$'
rpm -qa > /tmp/rpm-all.txt
grep -i '^handy' /tmp/rpm-all.txt
grep -i '^claude-desktop' /tmp/rpm-all.txt || echo "::warning::Claude desktop is not installed"

# --- llama.cpp: upstream's Vulkan build (pinned + checksum, so fatal) --------
# Installed to /usr/lib/llama.cpp; the binaries find their libraries there
# through RUNPATH=$ORIGIN, and /usr/bin gets a link to each tool.
LLAMA_TGZ="llama-${LLAMACPP_BUILD}-bin-ubuntu-vulkan-x64.tar.gz"
curl -fsSL --retry 3 "${AUTH[@]}" -o "/tmp/${LLAMA_TGZ}" \
    "https://github.com/ggml-org/llama.cpp/releases/download/${LLAMACPP_BUILD}/${LLAMA_TGZ}"
echo "${LLAMACPP_SHA256}  /tmp/${LLAMA_TGZ}" | sha256sum -c -
rm -rf /tmp/llama /usr/lib/llama.cpp
mkdir -p /tmp/llama
tar -xzf "/tmp/${LLAMA_TGZ}" -C /tmp/llama
mv "/tmp/llama/llama-${LLAMACPP_BUILD}" /usr/lib/llama.cpp
chown -R root:root /usr/lib/llama.cpp
for tool in /usr/lib/llama.cpp/llama-*; do
    if [[ -f ${tool} && -x ${tool} ]]; then
        ln -sf "${tool}" "/usr/bin/${tool##*/}"
    fi
done
echo "${LLAMACPP_BUILD}" > /usr/lib/llama.cpp/VERSION
rm -rf /tmp/llama "/tmp/${LLAMA_TGZ}"
# The system libraries it links against (by soname, whatever Fedora calls
# the package), then: every library resolves (no ROCm, no CUDA), tools start
dnf5 -y install --setopt=install_weak_deps=False 'libvulkan.so.1()(64bit)' \
    'libgomp.so.1()(64bit)' 'libssl.so.3()(64bit)' 'libcrypto.so.3()(64bit)' 'libz.so.1()(64bit)'
# Every library resolves (no ROCm, no CUDA), and the tools start
ldd /usr/lib/llama.cpp/llama-server /usr/lib/llama.cpp/*.so* > /tmp/llama-ldd.txt
if grep 'not found' /tmp/llama-ldd.txt; then
    echo "::error::llama.cpp: libraries missing (above)"; exit 1
fi
llama-server --version
llama-cli --version

# --- Steam (native), GameMode, MangoHud ---------------------------------------
# Native RPM from RPM Fusion nonfree, not the Flatpak (Markus, 2026-12-07; the
# same set is in all three Valhalla builds). Games run on the same kernel either
# way; native keeps Steam's 32-bit graphics libraries in the same image as the
# 64-bit ones, so they always match the driver. Steam updates its own client in
# ~/.local/share/Steam. Strict install: a missing piece fails the build.
GAMING=(steam gamemode mangohud
        mesa-dri-drivers.i686 mesa-vulkan-drivers.i686 vulkan-loader.i686)
dnf5 -y install "${NOKERNEL[@]}" "${NOROCM[@]}" --setopt=install_weak_deps=False "${GAMING[@]}"
rpm -q steam gamemode mangohud mesa-vulkan-drivers.i686
command -v steam >/dev/null
command -v gamemoderun >/dev/null

# --- What stage 2 cost (for docs/addon-research.md) --------------------------
AFTER_MIB=$(rpm_mib)
AFTER_COUNT=$(rpm -qa | wc -l)
echo "::notice::Stage 2: $((AFTER_COUNT - BEFORE_COUNT)) packages, $((AFTER_MIB - BEFORE_MIB)) MiB installed"

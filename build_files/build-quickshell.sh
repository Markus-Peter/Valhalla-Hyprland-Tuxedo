#!/usr/bin/bash
# Build stage: Quickshell exactly as Omarchy ships it – the pinned commit plus
# Omarchy's patches. Omarchy's shell is written against that build; the plain
# 0.3.2 release from the COPR lacks the patches.
#
# Quickshell uses Qt's private API, so it only runs on the exact Qt it was
# built against. The Qt versions are recorded in /out/qt.nevra and the final
# image refuses to build if its Qt differs.
#
# Output:
#   /out/root/...     files to copy into the image
#   /out/qt.nevra     Qt packages Quickshell was built against
set -euxo pipefail

CTX=/ctx
# shellcheck source=versions.env
source "${CTX}/build_files/versions.env"

# Same package versions as the final image (which also upgrades first)
dnf5 -y upgrade --refresh
dnf5 -y install --setopt=install_weak_deps=False \
    gcc-c++ cmake ninja-build pkgconf-pkg-config curl tar gzip patch \
    cli11-devel jemalloc-devel glib2-devel polkit-devel pam-devel \
    pipewire-devel libdrm-devel mesa-libgbm-devel mesa-libEGL-devel libxcb-devel \
    wayland-devel wayland-protocols-devel \
    qt6-qtbase-devel qt6-qtbase-private-devel \
    qt6-qtdeclarative-devel qt6-qtdeclarative-private-devel \
    qt6-qtwayland-devel qt6-qtsvg-devel qt6-qtshadertools-devel \
    vulkan-headers spirv-tools glslang-devel libzstd-devel

cd /tmp
curl -fsSL -o quickshell.tar.gz \
    "https://github.com/quickshell-mirror/quickshell/archive/${QUICKSHELL_COMMIT}.tar.gz"
tar -xzf quickshell.tar.gz
SRC="/tmp/quickshell-${QUICKSHELL_COMMIT}"
test -f "${SRC}/CMakeLists.txt"

cd "${SRC}"
for p in load_qtquick_611 quickshell-layershell-cursor quickshell-async-powerprofiles; do
    patch -Np1 --fuzz=0 -i "${CTX}/build_files/patches/quickshell/${p}.patch"
done

# GIT_REVISION: the build otherwise asks git, and this is a tarball
cmake -G Ninja -S "${SRC}" -B /tmp/qs-build -W no-dev \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DINSTALL_QMLDIR=/usr/lib64/qt6/qml \
    -DDISTRIBUTOR="Valhalla (Omarchy build)" \
    -DGIT_REVISION="${QUICKSHELL_COMMIT}" \
    -DCRASH_HANDLER=OFF
cmake --build /tmp/qs-build

mkdir -p /out/root
DESTDIR=/out/root cmake --install /tmp/qs-build
install -Dm644 "${SRC}/LICENSE" /out/root/usr/share/licenses/quickshell/LICENSE

test -x /out/root/usr/bin/quickshell
test -d /out/root/usr/lib64/qt6/qml/Quickshell
rpm -q qt6-qtbase qt6-qtdeclarative qt6-qtwayland qt6-qtsvg | sed 's/\.[^.]*$//' > /out/qt.nevra
cat /out/qt.nevra
find /out/root -maxdepth 6 | sort | head -50

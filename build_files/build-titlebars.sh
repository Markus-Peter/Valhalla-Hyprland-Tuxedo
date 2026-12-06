#!/usr/bin/bash
# Build stage: compiles omarchy-hyprland-titlebars (min / max / close buttons)
# against the Hyprland from the COPR. A Hyprland plugin only loads into the
# exact Hyprland build it was compiled against, so the final image installs the
# Hyprland NEVRA recorded here (/out/hyprland.nevra).
#
# Output:
#   /out/root/...            files to copy into the image
#   /out/hyprland.nevra      the Hyprland package the plugin was built against
set -euxo pipefail

CTX=/ctx
# shellcheck source=versions.env
source "${CTX}/build_files/versions.env"
bash "${CTX}/build_files/hyprland-repo.sh"

dnf5 -y install --setopt=install_weak_deps=False \
    gcc-c++ cmake make pkgconf-pkg-config curl tar gzip \
    lua-devel cairo-devel pango-devel

# Hyprland of the pinned series, plus its headers of the SAME version-release
dnf5 -y install "hyprland-${HYPRLAND_SERIES}.*" || dnf5 -y install hyprland
HVR=$(rpm -q --qf '%{VERSION}-%{RELEASE}' hyprland)
echo "Hyprland from COPR: ${HVR}"
[[ ${HVR} == ${HYPRLAND_SERIES}.* ]] || { echo "::error::Hyprland ${HVR} is not in the ${HYPRLAND_SERIES} series"; exit 1; }
dnf5 -y install "hyprland-devel-${HVR}" || dnf5 -y install 'pkgconfig(hyprland)'
pkg-config --exists hyprland || { echo "::error::hyprland.pc not installed – no Hyprland headers"; exit 1; }

# Install whatever the plugin's pkg-config modules (and theirs) still need.
# pkgconf names the first missing module per run, so repeat until it resolves.
MODS=(hyprland hyprgraphics libdrm libinput libudev pixman-1 wayland-server xkbcommon)
for attempt in $(seq 1 30); do
    if out=$(pkg-config --cflags --libs "${MODS[@]}" 2>&1); then
        echo "pkg-config modules resolved after ${attempt} attempt(s)"
        break
    fi
    mapfile -t missing < <(
        { grep -oE "Package '[^']+', required by" <<<"${out}" | cut -d"'" -f2
          grep -oE "Package [^ ']+ was not found" <<<"${out}" | cut -d' ' -f2
          grep -oE "No package '[^']+' found" <<<"${out}" | cut -d"'" -f2; } | sort -u)
    if ((${#missing[@]} == 0)); then
        echo "${out}"
        echo "::error::pkg-config failed and no missing module could be named"
        exit 1
    fi
    echo "Missing pkg-config modules: ${missing[*]}"
    pcs=()
    for m in "${missing[@]}"; do pcs+=("pkgconfig(${m})"); done
    dnf5 -y install --setopt=install_weak_deps=False "${pcs[@]}"
    if ((attempt == 30)); then echo "::error::pkg-config deps did not resolve"; exit 1; fi
done

# Source tarball, verified against the checksum omarchy-pkgs uses
cd /tmp
curl -fsSL -o titlebars.tar.gz \
    "https://github.com/omacom/omarchy-hyprland-titlebars/archive/refs/tags/v${TITLEBARS_VERSION}.tar.gz"
echo "${TITLEBARS_SHA256}  titlebars.tar.gz" | sha256sum -c -
tar -xzf titlebars.tar.gz
SRC="/tmp/omarchy-hyprland-titlebars-${TITLEBARS_VERSION}"

cmake -S "${SRC}" -B /tmp/tb-build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build /tmp/tb-build -j"$(nproc)"

mkdir -p /out/root
DESTDIR=/out/root cmake --install /tmp/tb-build
install -Dm644 "${SRC}/LICENSE"     /out/root/usr/share/licenses/omarchy-hyprland-titlebars/LICENSE
install -Dm644 "${SRC}/LICENSE.MIT" /out/root/usr/share/licenses/omarchy-hyprland-titlebars/LICENSE.MIT

# Omarchy loads the plugin from exactly this path
test -f /out/root/usr/lib/omarchy-hyprland-titlebars/titlebars.so
rpm -q hyprland > /out/hyprland.nevra
cat /out/hyprland.nevra
find /out -type f | sort

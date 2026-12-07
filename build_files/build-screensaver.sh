#!/usr/bin/bash
# Build stage: Omarchy's screensaver (github.com/omacom/omarchy-screensaver,
# MIT), as omarchy-pkgs builds it, with Valhalla's look: its art as the
# built-in default instead of the "omarchy" box, smaller characters, a theme
# background, and matrix rain with check marks (screensaver-patch.py; the
# launcher overrides/omarchy-launch-screensaver passes the theme's colours).
#
# Output:
#   /out/root/...   files to copy into the image
set -euxo pipefail

CTX=/ctx
# shellcheck source=versions.env
source "${CTX}/build_files/versions.env"

dnf5 -y upgrade --refresh
dnf5 -y install --setopt=install_weak_deps=False \
    cargo rust gcc pkgconf-pkg-config curl tar gzip git python3 \
    libxkbcommon-devel fontconfig-devel

name=omarchy-screensaver-${SCREENSAVER_VERSION}
curl -fsSL --retry 3 -o /tmp/screensaver.tar.gz \
    "https://github.com/omacom/omarchy-screensaver/archive/refs/tags/v${SCREENSAVER_VERSION}.tar.gz"
echo "${SCREENSAVER_SHA256}  /tmp/screensaver.tar.gz" | sha256sum -c -
tar -xzf /tmp/screensaver.tar.gz -C /tmp
cd "/tmp/${name}"

# Valhalla's art as the default (the file is include_str!'d at build time)
test -f assets/screensaver.txt
cp "${CTX}/build_files/branding/ascii/screensaver.txt" assets/screensaver.txt

# The effects library (ttfx, MIT) at the commit Cargo.lock pins, patched
grep -q "ttfx?tag=v0.5.1#${TTFX_COMMIT}" Cargo.lock
git clone -q https://github.com/omacom/ttfx /tmp/ttfx
git -C /tmp/ttfx checkout -q "${TTFX_COMMIT}"
python3 "${CTX}/build_files/screensaver-patch.py" src /tmp/ttfx/src
cat >> Cargo.toml <<'TOML'

[patch."https://github.com/omacom/ttfx"]
ttfx = { path = "/tmp/ttfx" }
TOML

export CARGO_HOME=/tmp/cargo CARGO_TARGET_DIR=/tmp/target
# Not --locked: the [patch] swaps ttfx's source in Cargo.lock; every other
# crate stays at its locked version (cargo only re-resolves the patched one)
cargo build --release
install -Dm644 /tmp/ttfx/LICENSE /out/root/usr/share/licenses/ttfx/LICENSE

# omarchy-launch-screensaver in Omarchy hands off to this path
install -Dm755 /tmp/target/release/omarchy-launch-screensaver \
    /out/root/usr/lib/omarchy-screensaver/omarchy-screensaver
install -Dm644 LICENSE /out/root/usr/share/licenses/omarchy-screensaver/LICENSE
install -Dm644 README.md /out/root/usr/share/doc/omarchy-screensaver/README.md
/out/root/usr/lib/omarchy-screensaver/omarchy-screensaver --help >/dev/null

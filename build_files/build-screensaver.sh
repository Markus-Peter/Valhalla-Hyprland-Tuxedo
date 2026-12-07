#!/usr/bin/bash
# Build stage: Omarchy's screensaver (github.com/omacom/omarchy-screensaver,
# MIT), as omarchy-pkgs builds it, with Valhalla's art as the built-in
# default instead of the "omarchy" box.
#
# Output:
#   /out/root/...   files to copy into the image
set -euxo pipefail

CTX=/ctx
# shellcheck source=versions.env
source "${CTX}/build_files/versions.env"

dnf5 -y upgrade --refresh
dnf5 -y install --setopt=install_weak_deps=False \
    cargo rust gcc pkgconf-pkg-config curl tar gzip \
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

export CARGO_HOME=/tmp/cargo CARGO_TARGET_DIR=/tmp/target
cargo build --locked --release

# omarchy-launch-screensaver in Omarchy hands off to this path
install -Dm755 /tmp/target/release/omarchy-launch-screensaver \
    /out/root/usr/lib/omarchy-screensaver/omarchy-screensaver
install -Dm644 LICENSE /out/root/usr/share/licenses/omarchy-screensaver/LICENSE
install -Dm644 README.md /out/root/usr/share/doc/omarchy-screensaver/README.md
/out/root/usr/lib/omarchy-screensaver/omarchy-screensaver --help >/dev/null

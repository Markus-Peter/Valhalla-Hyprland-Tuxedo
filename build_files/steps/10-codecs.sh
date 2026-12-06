#!/usr/bin/bash
# Full multimedia codecs (Fedora only ships the patent-free subsets).
set -euxo pipefail

# Bring the base image's packages to the current repo versions first.
# (kernel excluded: a second kernel in the image breaks bootc, and the TUXEDO
#  modules are built for the image kernel later anyway)
dnf5 -y upgrade --refresh --exclude='kernel*'

# RPM Fusion's ffmpeg replaces Fedora's ffmpeg-free / *-free libraries.
# install (not swap) works whether or not ffmpeg-free is in the base image.
dnf5 -y install --allowerasing --exclude='kernel*' ffmpeg

dnf5 -y install --setopt=install_weak_deps=False --exclude='kernel*' \
    gstreamer1-plugins-bad-freeworld \
    gstreamer1-plugins-ugly \
    gstreamer1-plugin-libav \
    libdvdcss

# Hardware H.264/H.265 decoding (mesa freeworld) – best effort only.
# Since Fedora 44 the VA-API drivers live inside mesa-dri-drivers, and RPM
# Fusion's freeworld build conflicts with it; forcing the swap erases the whole
# graphics stack. Try it cleanly, never with --allowerasing.
if dnf5 -y swap mesa-dri-drivers mesa-va-drivers-freeworld; then
    echo "mesa freeworld installed"
else
    echo "::warning::mesa-va-drivers-freeworld not installable cleanly – keeping Fedora mesa (H.264/H.265 decode on CPU)"
fi

rpm -q ffmpeg
bash "${CTX}/build_files/check-desktop.sh" base

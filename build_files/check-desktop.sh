#!/usr/bin/bash
# Fails the build if a core part of the system has gone missing.
# Package swaps/removals can silently take the desktop down with them.
#   check-desktop.sh base   – Wayland/graphics/session basics (from the base image)
#   check-desktop.sh full   – plus Hyprland, Quickshell and the login screen
set -euo pipefail

BASE=(
    mesa-dri-drivers mesa-vulkan-drivers
    NetworkManager pipewire wireplumber
    xdg-desktop-portal flatpak bootc rpm-ostree
)
FULL=(
    hyprland uwsm xdg-desktop-portal-hyprland
    sddm foot jq perl lua
)

CORE=("${BASE[@]}")
[[ ${1:-full} == full ]] && CORE+=("${FULL[@]}")

missing=()
for p in "${CORE[@]}"; do
    rpm -q --whatprovides "${p}" >/dev/null 2>&1 || missing+=("${p}")
done

# Quickshell is built from source, not an RPM
[[ ${1:-full} == full ]] && { [[ -x /usr/bin/quickshell ]] || missing+=(quickshell); }

if ((${#missing[@]})); then
    echo "::error::Core packages missing: ${missing[*]}"
    exit 1
fi
echo "Desktop check (${1:-full}) OK – ${#CORE[@]} core packages present"

#!/usr/bin/bash
# Adds the nett00n/hyprland COPR (maintained fork of solopasha/hyprland).
# Used by BOTH the plugin build stage and the final image, so the plugin is
# always compiled against the exact Hyprland that ships.
set -euo pipefail

COPR=https://download.copr.fedorainfracloud.org/results/nett00n/hyprland
cat > /etc/yum.repos.d/hyprland-copr.repo <<EOF
[copr:nett00n:hyprland]
name=Hyprland (COPR nett00n/hyprland)
baseurl=${COPR}/fedora-\$releasever-\$basearch/
type=rpm-md
gpgcheck=1
gpgkey=${COPR}/pubkey.gpg
repo_gpgcheck=0
enabled=1
enabled_metadata=1
skip_if_unavailable=False
# Quickshell is built from source (build-quickshell.sh), not taken from here
excludepkgs=quickshell*
EOF

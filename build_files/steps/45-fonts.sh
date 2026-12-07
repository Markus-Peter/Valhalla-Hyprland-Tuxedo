#!/usr/bin/bash
# JetBrains Mono Nerd Font – Omarchy's system font (bar, terminal, menus).
# Not packaged in Fedora; taken from the Nerd Fonts GitHub release.
set -euxo pipefail

# shellcheck source=../versions.env
source "${CTX}/build_files/versions.env"

AUTH=()
if [[ -s /run/secrets/GITHUB_TOKEN ]]; then
    AUTH=(-H "Authorization: Bearer $(cat /run/secrets/GITHUB_TOKEN)")
fi

# Pinned release + checksum (versions.env)
font=JetBrainsMono
curl -fsSL --retry 3 -o "/tmp/${font}.tar.xz" \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/v${NERD_FONTS_VERSION}/${font}.tar.xz"
echo "${JETBRAINSMONO_NF_SHA256}  /tmp/${font}.tar.xz" | sha256sum -c -
mkdir -p "/usr/share/fonts/nerd-fonts/${font}"
tar -xJf "/tmp/${font}.tar.xz" -C "/usr/share/fonts/nerd-fonts/${font}"
rm -f "/tmp/${font}.tar.xz"
fc-cache -f /usr/share/fonts
# (no 'fc-list | grep -q': grep quitting early kills fc-list with SIGPIPE under pipefail)
fc-list : family > /tmp/font-families.txt
grep -q 'JetBrainsMono Nerd Font' /tmp/font-families.txt
bash "${CTX}/build_files/component.sh" nerd-fonts /usr/share/fonts/nerd-fonts

# Material Symbols – Google's icon font (Apache-2.0), used by Omarchy addons
# (calendar, Shibumi, OmaQ). Not packaged in Fedora; taken from Google's repo.
# Pinned to a commit (versions.env). Best effort: a failed download only warns.
MS_BASE=https://raw.githubusercontent.com/google/material-design-icons/${MATERIAL_SYMBOLS_COMMIT}/variablefont
install -d /usr/share/fonts/material-symbols
ms_ok=0
for style in Outlined Rounded Sharp; do
    file="MaterialSymbols${style}[FILL,GRAD,opsz,wght].ttf"
    url="${MS_BASE}/MaterialSymbols${style}%5BFILL,GRAD,opsz,wght%5D.ttf"
    if curl -fsSL "${AUTH[@]}" -o "/usr/share/fonts/material-symbols/${file}" "${url}"; then
        ms_ok=$((ms_ok + 1))
    else
        rm -f "/usr/share/fonts/material-symbols/${file}"
        echo "::warning::Material Symbols ${style} not downloaded"
    fi
done
if ((ms_ok > 0)); then
    fc-cache -f /usr/share/fonts/material-symbols
    fc-list : family > /tmp/font-families.txt
    if grep -q 'Material Symbols' /tmp/font-families.txt; then
        echo "Material Symbols installed (${ms_ok} styles)"
    else
        echo "::warning::Material Symbols files downloaded but fontconfig doesn't list them"
    fi
    bash "${CTX}/build_files/component.sh" material-symbols /usr/share/fonts/material-symbols
else
    rmdir /usr/share/fonts/material-symbols
fi

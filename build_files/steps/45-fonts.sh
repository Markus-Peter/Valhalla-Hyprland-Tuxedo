#!/usr/bin/bash
# JetBrains Mono Nerd Font – Omarchy's system font (bar, terminal, menus).
# Not packaged in Fedora; taken from the Nerd Fonts GitHub release.
set -euxo pipefail

AUTH=()
if [[ -s /run/secrets/GITHUB_TOKEN ]]; then
    AUTH=(-H "Authorization: Bearer $(cat /run/secrets/GITHUB_TOKEN)")
fi

latest_asset() {
    # $1 = owner/repo, $2 = regex the asset URL must match
    curl -fsSL "${AUTH[@]}" "https://api.github.com/repos/$1/releases/latest" \
        | grep -oE '"browser_download_url": *"[^"]+"' \
        | cut -d'"' -f4 \
        | grep -E "$2" \
        | sed -n 1p   # not head: it would SIGPIPE the pipeline
}

for font in JetBrainsMono; do
    URL=$(latest_asset ryanoasis/nerd-fonts "/${font}\.tar\.xz$")
    echo "Nerd Font ${font}: ${URL}"; test -n "${URL}"
    mkdir -p "/usr/share/fonts/nerd-fonts/${font}"
    curl -fsSL "${URL}" | tar -xJ -C "/usr/share/fonts/nerd-fonts/${font}"
done
fc-cache -f /usr/share/fonts
# (no 'fc-list | grep -q': grep quitting early kills fc-list with SIGPIPE under pipefail)
fc-list : family > /tmp/font-families.txt
grep -q 'JetBrainsMono Nerd Font' /tmp/font-families.txt
bash "${CTX}/build_files/component.sh" nerd-fonts /usr/share/fonts/nerd-fonts

# Material Symbols – Google's icon font (Apache-2.0), used by Omarchy addons
# (calendar, Shibumi, OmaQ). Not packaged in Fedora; taken from Google's repo.
# Best effort: a failed download only warns.
MS_BASE=https://raw.githubusercontent.com/google/material-design-icons/master/variablefont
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

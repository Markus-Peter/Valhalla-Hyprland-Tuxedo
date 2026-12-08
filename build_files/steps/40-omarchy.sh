#!/usr/bin/bash
# Omarchy's desktop (MIT): Quickshell shell, Hyprland Lua config, themes and
# scripts – installed into the image the same way the omarchy and
# omarchy-settings Arch packages lay it out, minus the Arch-only parts
# (pacman hooks, mkinitcpio, Limine, Snapper, /etc overrides).
#
#   /usr/share/omarchy/…   read-only defaults, updated with the image
#   /usr/bin/omarchy-*     commands
#   /etc/skel/.config/…    seeded into every NEW user's home
set -euxo pipefail

# shellcheck source=../versions.env
source "${CTX}/build_files/versions.env"

AUTH=()
if [[ -s /run/secrets/GITHUB_TOKEN ]]; then
    AUTH=(-H "Authorization: Bearer $(cat /run/secrets/GITHUB_TOKEN)")
fi

WORK=/tmp/omarchy-src
mkdir -p "${WORK}"
cd "${WORK}"

# --- Sources ---------------------------------------------------------------
curl -fsSL "${AUTH[@]}" -o omarchy.tar.gz \
    "https://github.com/omacom/omarchy/archive/${OMARCHY_COMMIT}.tar.gz"
tar -xzf omarchy.tar.gz
SRC="${WORK}/omarchy-${OMARCHY_COMMIT}"
ls "${WORK}"
test -d "${SRC}/shell"
test -d "${SRC}/default/hypr"
test -d "${SRC}/bin"

curl -fsSL -o backgrounds.tar.gz \
    "https://github.com/omacom/omarchy-themes-backgrounds/archive/refs/tags/v${OMARCHY_BACKGROUNDS_VERSION}.tar.gz"
echo "${OMARCHY_BACKGROUNDS_SHA256}  backgrounds.tar.gz" | sha256sum -c -
tar -xzf backgrounds.tar.gz
BG="${WORK}/omarchy-themes-backgrounds-${OMARCHY_BACKGROUNDS_VERSION}"
test -d "${BG}"

OMA=/usr/share/omarchy
cd "${SRC}"

# --- Commands --------------------------------------------------------------
install -d "${OMA}/bin"
for bin in bin/*; do
    [[ -f ${bin} ]] || continue
    base=${bin##*/}
    install -Dm755 "${bin}" "/usr/bin/${base}"
    ln -sfn "/usr/bin/${base}" "${OMA}/bin/${base}"
done

# --- Read-only trees ---------------------------------------------------------
for dir in default shell themes icons install migrations config applications; do
    [[ -d ${dir} ]] && cp -a "${dir}" "${OMA}/"
done
rm -rf "${OMA}"/applications/icons
install -Dm644 version "${OMA}/version"
# Omarchy is MIT: its copyright notice ships with every copy
install -Dm644 LICENSE /usr/share/licenses/omarchy/LICENSE
for lic in "${BG}"/LICENSE*; do
    [[ -f ${lic} ]] && install -Dm644 "${lic}" "/usr/share/licenses/omarchy-themes-backgrounds/${lic##*/}"
done
echo "${OMARCHY_VERSION}" > "${OMA}/upstream-version"

# --- Branding: Valhalla's own art where Omarchy shows its logo --------------
# icon.txt / logo.txt are what `omarchy branding … reset` and
# omarchy-show-logo use; branding/*.txt is what the About window (fastfetch,
# /etc/fastfetch/config.jsonc from system_files) and the screensaver read,
# seeded into every home by valhalla-session (existing files are kept).
ART="${CTX}/build_files/branding/ascii"
install -Dm644 "${ART}/about.txt" "${OMA}/icon.txt"
install -Dm644 "${ART}/screensaver.txt" "${OMA}/logo.txt"
for dest in "${OMA}/config/omarchy/branding" /etc/skel/.config/omarchy/branding; do
    install -Dm644 "${ART}/about.txt" "${dest}/about.txt"
    install -Dm644 "${ART}/screensaver.txt" "${dest}/screensaver.txt"
done

# --- Screensaver (built in its own stage, build-screensaver.sh) -------------
cp -a /screensaver/root/. /
test -x /usr/lib/omarchy-screensaver/omarchy-screensaver
grep -q 'omarchy-screensaver/omarchy-screensaver' /usr/bin/omarchy-launch-screensaver

# Theme background stills come from their own repo
rm -rf "${OMA}"/themes/*/backgrounds
(
    cd "${BG}"
    for still in */*; do
        [[ -f ${still} ]] || continue
        theme=${still%%/*}
        [[ -d ${OMA}/themes/${theme} ]] || continue
        install -Dm644 "${still}" "${OMA}/themes/${theme}/backgrounds/${still#*/}"
    done
)

# --- Defaults for new users (/etc/skel) ------------------------------------
install -d /etc/skel/.config
cp -a config/. /etc/skel/.config/

# foot: Windows-style copy/paste. Ctrl+V pastes (its terminal meaning, insert
# next key literally, is rarely needed). Ctrl+C copies the selection and
# Ctrl+Shift+C sends the interrupt (^C) instead - swapped, since one key
# can't do both.
for foot_ini in "${OMA}/config/foot/foot.ini" /etc/skel/.config/foot/foot.ini; do
    sed -i 's/^clipboard-paste=Shift+Insert /clipboard-paste=Control+v Shift+Insert /' "${foot_ini}"
    grep -q '^clipboard-paste=Control+v ' "${foot_ini}"
    sed -i 's/^clipboard-copy=Control+Insert Control+Shift+c /clipboard-copy=Control+c Control+Insert /' "${foot_ini}"
    grep -q '^clipboard-copy=Control+c Control+Insert ' "${foot_ini}"
    grep -q '^\[text-bindings\]' "${foot_ini}"
    sed -i 's/^\[text-bindings\]$/&\n# Valhalla: Ctrl+C copies, so Ctrl+Shift+C sends the interrupt (^C)\n\\x03=Control+Shift+c/' "${foot_ini}"
    grep -qx '\\x03=Control+Shift+c' "${foot_ini}"
done
# Universal copy (Super+C) sent Ctrl+Shift+C to terminals, which now
# interrupts: send Ctrl+Insert there, which foot copies with.
CLIP="${OMA}/default/hypr/bindings/clipboard.lua"
grep -q 'universal_clipboard_shortcut("CTRL", "C", "CTRL SHIFT", "C")' "${CLIP}"
sed -i 's/universal_clipboard_shortcut("CTRL", "C", "CTRL SHIFT", "C")/universal_clipboard_shortcut("CTRL", "C", "CTRL", "Insert")/' "${CLIP}"
grep -q 'universal_clipboard_shortcut("CTRL", "C", "CTRL", "Insert")' "${CLIP}"
# Hidden helper launchers only – the web-app launchers stay opt-in
install -d /etc/skel/.local/share/applications
if compgen -G 'applications/hidden/*.desktop' >/dev/null; then
    cp applications/hidden/*.desktop /etc/skel/.local/share/applications/
fi
# New users start on this release: mark its migrations as done
if compgen -G 'migrations/*.sh' >/dev/null; then
    install -d /etc/skel/.local/state/omarchy/migrations
    for m in migrations/*.sh; do touch "/etc/skel/.local/state/omarchy/migrations/${m##*/}"; done
fi

# Omarchy's own app entries – everything except the web-app shortcuts and
# apps that aren't installed (Herdr, Game Vibes, HEY/Zoom link handlers).
# System-wide, so users that predate the image get them too.
#  - foot.desktop: Omarchy's terminal lookup (Super + Enter) asks for exactly
#    this name; Fedora's foot only ships org.codeberg.dnkl.foot.desktop
#  - omarchy-terminal / -browser / -agent: what the dock pins
for launcher in applications/foot.desktop applications/omarchy-*.desktop "applications/Activity Monitor.desktop"; do
    [[ -f ${launcher} ]] && install -Dm644 "${launcher}" "/usr/share/applications/${launcher##*/}"
done
test -f /usr/share/applications/foot.desktop
test -f /usr/share/applications/omarchy-terminal.desktop
# One "Foot" in the app list, not three
for entry in /usr/share/applications/org.codeberg.dnkl.foot*.desktop; do
    [[ -f ${entry} ]] && ! grep -q '^NoDisplay=true' "${entry}" && sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "${entry}"
done

# Chromium under the names Omarchy expects (chromium.desktop / `chromium`);
# Fedora calls it chromium-browser. Default browser: Chromium instead of
# Google Chrome (not installed). Web apps need a Chromium-based browser.
if [[ -f /usr/share/applications/chromium-browser.desktop ]]; then
    cp /usr/share/applications/chromium-browser.desktop /usr/share/applications/chromium.desktop
    sed -i '/^\[Desktop Entry\]/a NoDisplay=true' /usr/share/applications/chromium-browser.desktop
    [[ -e /usr/bin/chromium ]] || ln -s chromium-browser /usr/bin/chromium
else
    echo "::warning::chromium-browser.desktop not found – no default browser"
fi

# Claude as a web app (own window, own dock icon)
install -Dm644 applications/icons/omarchy-agent-claude.png /usr/share/pixmaps/valhalla-claude.png
cat > /usr/share/applications/valhalla-claude.desktop <<'EOF'
[Desktop Entry]
Version=1.0
Name=Claude
Comment=Claude (claude.ai) as a web app
Exec=omarchy-launch-webapp https://claude.ai/
Terminal=false
Type=Application
Icon=valhalla-claude
StartupNotify=true
Categories=Network;Office;
EOF

# --- Session / XDG defaults --------------------------------------------------
install -Dm644 default/uwsm/env.d/10-omarchy /usr/share/uwsm/env.d/10-omarchy
install -Dm644 default/environment.d/10-omarchy-fcitx.conf /usr/lib/environment.d/10-omarchy-fcitx.conf
install -Dm644 default/fontconfig/conf.avail/50-omarchy.conf /usr/share/fontconfig/conf.avail/50-omarchy.conf
ln -sfn /usr/share/fontconfig/conf.avail/50-omarchy.conf /etc/fonts/conf.d/50-omarchy.conf
install -Dm644 default/xdg-terminal-exec/hyprland-xdg-terminals.list /usr/share/xdg-terminal-exec/hyprland-xdg-terminals.list
install -Dm644 default/applications/mimeapps.list /usr/share/applications/mimeapps.list
sed -i 's/google-chrome\.desktop/chromium.desktop/g' /usr/share/applications/mimeapps.list
grep -q 'x-scheme-handler/https=chromium.desktop' /usr/share/applications/mimeapps.list
# Omarchy's own viewers (Omaview, Folio, Omawrite) are Arch-only: images open
# in imv, videos/music in mpv, folders in Nautilus, Markdown in the editor
sed -i -E \
    -e 's#^(image/[^=]+)=omaview\.desktop#\1=imv.desktop#' \
    -e 's#^((video|audio)/[^=]+)=omaview\.desktop#\1=mpv.desktop#' \
    -e 's#^(application/ogg)=omaview\.desktop#\1=mpv.desktop#' \
    -e 's#=folio\.desktop#=org.gnome.Nautilus.desktop#' \
    -e 's#=omawrite\.desktop#=omarchy-launch-editor.desktop#' \
    /usr/share/applications/mimeapps.list
if grep -nE 'omaview|folio|omawrite' /usr/share/applications/mimeapps.list; then
    echo "::error::mimeapps.list still names an Arch-only Omarchy app (above)"
    exit 1
fi
for entry in imv mpv org.gnome.Papers org.gnome.Nautilus; do
    test -f "/usr/share/applications/${entry}.desktop"
done
install -Dm644 default/fonts/omarchy/omarchy.ttf /usr/share/fonts/omarchy/omarchy.ttf
for policy in default/polkit/*.policy; do
    [[ -f ${policy} ]] && install -Dm644 "${policy}" "/usr/share/polkit-1/actions/${policy##*/}"
done

# Passwordless grants for the root helpers Omarchy runs from menus and panels,
# where there's no terminal to ask for a password (without them every theme
# switch pops a pkexec prompt). Each rule allows one helper with fixed argument
# shapes, for %wheel. Left out because their helpers write into read-only /usr
# on bootc: omarchy-locale-generate (locale-archive) and
# omarchy-install-chromium-claude (/usr/share/chromium/extensions).
for rule in omarchy-theme-browser omarchy-theme-splash omarchy-dns omarchy-tzupdate; do
    install -Dm440 "etc/sudoers.d/${rule}" "/etc/sudoers.d/${rule}"
    visudo -cf "/etc/sudoers.d/${rule}"
done

# Chromium machine policy (Fedora's Chromium reads /etc/chromium/policies).
# omarchy-theme-set-browser-policy writes the theme color only into a managed
# dir that already exists, so it has to be created here.
install -d -m755 /etc/chromium/policies/managed /etc/chromium/policies/recommended
install -m644 -T default/chromium/policies/omarchy.json /etc/chromium/policies/managed/omarchy.json
install -m644 -T default/chromium/policies/omarchy-recommended.json /etc/chromium/policies/recommended/omarchy.json

# Omarchy's own XKB option (Shift + Caps Lock = Compose), used by its Hyprland
# keyboard config. libxkbcommon reads /etc/xkb before the system rules.
cp -a etc/xkb /etc/

# systemd user units (Omarchy enables the ones it wants on first login)
install -d /usr/lib/systemd/user
for unit in default/systemd/user/*.service default/systemd/user/*.timer; do
    [[ -f ${unit} ]] && install -Dm644 "${unit}" "/usr/lib/systemd/user/${unit##*/}"
done
for dropin in default/systemd/user/*.d; do
    [[ -d ${dropin} ]] && cp -a "${dropin}" /usr/lib/systemd/user/
done

# App icons the launcher and dock use (SVGs as-is; others resized when possible)
if [[ -d applications/icons ]]; then
    for icon in applications/icons/*; do
        [[ -f ${icon} ]] || continue
        name=${icon##*/}
        id=$(printf '%s\n' "${name%.*}" | tr '[:upper:]' '[:lower:]' | sed 's/[^[:alnum:]]\+/-/g; s/^-//; s/-$//')
        case "${name}" in
            *.svg) install -Dm644 "${icon}" "/usr/share/icons/hicolor/scalable/apps/${id}.svg" ;;
            *)
                if command -v magick >/dev/null; then
                    install -d /usr/share/icons/hicolor/256x256/apps
                    magick "${icon}" -thumbnail 256x256 -background transparent -gravity center -extent 256x256 \
                        "PNG32:/usr/share/icons/hicolor/256x256/apps/${id}.png"
                else
                    install -Dm644 "${icon}" "/usr/share/pixmaps/${id}.${name##*.}"
                fi
                ;;
        esac
    done
fi

# --- Valhalla changes on top of Omarchy -------------------------------------
# Menu: Arch-only entries removed, GUI apps re-pointed at Flatpaks, entries
# that need an optional command only shown when it's there (menu-patch.py)
python3 "${CTX}/build_files/menu-patch.py" "${OMA}/default/omarchy/omarchy-menu.jsonc"
# Visible texts that name Omarchy as the system say Valhalla (en, de)
python3 "${CTX}/build_files/i18n-patch.py" "${OMA}/default/i18n"
UTIL="${OMA}/default/hypr/bindings/utilities.lua"
grep -q '"Omarchy menu"' "${UTIL}"
sed -i 's/"Omarchy menu"/"Valhalla menu"/g' "${UTIL}"
# Display panel (Super + Ctrl + D): every resolution, labelled
# "1920x1080@60-16:9", not only the largest mode's proportions
python3 "${CTX}/build_files/monitor-panel-patch.py" "${OMA}/shell/plugins/panels/monitor"

# Fedora-atomic versions of the commands that would otherwise call pacman
for override in "${CTX}"/build_files/overrides/*; do
    install -Dm755 "${override}" "/usr/bin/${override##*/}"
done
# SSHD setup/removal: firewalld (valhalla-firewall) instead of ufw
python3 "${CTX}/build_files/firewall-patch.py" /usr/bin
# First-run's "enable user systemd units" also enables OWE (Omarchy's video
# wallpaper engine, an Arch-only package Valhalla doesn't ship). The missing
# unit failed the step, first-run never finished, and the welcome tips came
# back at every login. Skip OWE while it isn't installed.
UNITS="${OMA}/install/user/first-run/enable-user-units.sh"
grep -qx '  owed.service' "${UNITS}"
grep -qx 'omarchy-hook-install theme-set /usr/share/owe/10-owe-sync' "${UNITS}"
sed -i 's|^  owed.service$|  $([[ -f /usr/lib/systemd/user/owed.service ]] \&\& echo owed.service; true)|' "${UNITS}"
sed -i 's|^omarchy-hook-install theme-set /usr/share/owe/10-owe-sync$|[[ ! -f /usr/share/owe/10-owe-sync ]] \|\| omarchy-hook-install theme-set /usr/share/owe/10-owe-sync|' "${UNITS}"
bash -n "${UNITS}"
grep -q 'owed.service ]]' "${UNITS}"

# No Omarchy logo on screen: Valhalla has its own name and logo, and Omarchy's
# wordmark and mark are Omarchy's. The startup cover after login draws the
# Yggdrasil logo in the theme's accent (build_files/omarchy-ui/Logo.qml);
# the shutdown screen shows it in white like the boot splash
# (overrides/omarchy-theme-set-splash-icon for the themed copy, this picture
# for the fallback; 3840x2160 canvas, as ShutdownCover.qml expects).
test -f "${OMA}/default/splash/ui/Logo.qml"
install -m644 "${CTX}/build_files/omarchy-ui/Logo.qml" "${OMA}/default/splash/ui/Logo.qml"
VLOGO="${CTX}/system_files/usr/share/valhalla/branding/valhalla-logo.svg"
test -f "${OMA}/default/plymouth/shutdown.png"
sed 's/currentColor/#ffffff/g' "${VLOGO}" |
    magick -background black -density 400 svg:- -resize 240x240 -flatten \
        -gravity center -extent 3840x2160 -depth 8 "PNG24:${OMA}/default/plymouth/shutdown.png"
if grep -q 'wordmarkPath' "${OMA}/default/splash/ui/Logo.qml"; then
    echo "::error::Omarchy's wordmark is still in Logo.qml"; exit 1
fi

# App icon sets (Papercraft, Arcade) draw every icon in the theme's colours;
# apps without one keep their own and stand out in the dock. Valhalla's dock
# apps get one: Bazaar a drawing of its own (build_files/icons), Nautilus
# Omarchy's folder (Folio's), the Claude web app Omarchy's Claude icon.
for set in papercraft arcade; do
    test -d "${OMA}/icons/${set}"
    install -m644 "${CTX}"/build_files/icons/"${set}"/*.svg.tpl "${OMA}/icons/${set}/"
    cp "${OMA}/icons/${set}/folio.svg.tpl" "${OMA}/icons/${set}/org.gnome.Nautilus.svg.tpl"
    cp "${OMA}/icons/${set}/claude-desktop.svg.tpl" "${OMA}/icons/${set}/valhalla-claude.svg.tpl"
    for icon in io.github.kolunmi.Bazaar org.gnome.Nautilus valhalla-claude; do
        test -s "${OMA}/icons/${set}/${icon}.svg.tpl"
    done
done

# Valhalla icon set (the default): 90 drawings, as templates named after each
# app's Icon= (build_files/icons/valhalla, written by valhalla-src/generate.js;
# the ones in valhalla-src/cosmic-icons.js are taken over from Valhalla-COSMIC,
# so both builds show the same icons). Papercraft
# is the base underneath, so apps without a Valhalla drawing still take the
# theme's colours instead of their own.
VSET="${OMA}/icons/valhalla"
install -d "${VSET}"
cp -a "${OMA}"/icons/papercraft/*.svg.tpl "${VSET}/"
install -m644 "${CTX}"/build_files/icons/valhalla/*.svg.tpl "${VSET}/"
for icon in foot omarchy-terminal omarchy-browser chromium valhalla-claude org.gnome.Nautilus \
            io.github.kolunmi.Bazaar vscode firefox org.gnome.Papers application-x-executable \
            tuxedo-control-center virt-manager satty org.freecad.FreeCAD; do
    test -s "${VSET}/${icon}.svg.tpl"
    grep -q 'Valhalla icon set' "${VSET}/${icon}.svg.tpl"
done
# Every template only uses colour roles Omarchy's icon palette knows
grep -ohE '\{\{ *[a-z_]+ *\}\}' "${CTX}"/build_files/icons/valhalla/*.svg.tpl | sort -u > /tmp/icon-roles.txt
cat /tmp/icon-roles.txt
if grep -vE '\{\{ icon_(main|main_end|mark|shadow) \}\}' /tmp/icon-roles.txt; then
    echo "::error::Valhalla icon templates use unknown colour roles (above)"; exit 1
fi
# Valhalla is the set in use until the user picks another (Omarchy: Papercraft)
grep -q '\[\[ -n \$name \]\] || name="papercraft"' /usr/bin/omarchy-icons-current
sed -i 's/\[\[ -n \$name \]\] || name="papercraft"/[[ -n $name ]] || name="valhalla"/' /usr/bin/omarchy-icons-current
grep -q 'name="valhalla"' /usr/bin/omarchy-icons-current
# The picker's preview sheet, drawn in Tokyo Night like Omarchy's own sets
# (best effort: without it the picker draws one in the current theme)
if OMARCHY_PATH="${OMA}" timeout 300 omarchy-icons-preview "${VSET}" "${VSET}/preview.png" "${OMA}/themes/tokyo-night" &&
    [[ -s ${VSET}/preview.png ]]; then
    ls -l "${VSET}/preview.png"
else
    echo "::warning::no preview.png for the Valhalla icon set (the picker draws its own)"
    rm -f "${VSET}/preview.png"
fi
# Icons are drawn per user, on theme changes. This stamp lets a login after an
# image update redraw them once (hooks/icons-refresh, linked by valhalla-session).
install -d /usr/share/valhalla
find "${OMA}/icons" -type f -name '*.svg*' | sort > /tmp/icon-files.txt
xargs -d '\n' -a /tmp/icon-files.txt sha256sum > /tmp/icon-sums.txt
sha256sum < /tmp/icon-sums.txt | cut -d' ' -f1 > /usr/share/valhalla/icons.stamp
cat /usr/share/valhalla/icons.stamp

# Dock pins: only apps Valhalla has (Omarchy pins its own Arch-only apps)
DOCK_PINS='["omarchy-browser","omarchy-terminal","valhalla-claude","org.gnome.Nautilus","io.github.kolunmi.Bazaar"]'
for shell_json in "${OMA}/config/omarchy/shell.json" /etc/skel/.config/omarchy/shell.json; do
    jq --argjson pins "${DOCK_PINS}" '.dock.pinned = $pins' "${shell_json}" > /tmp/shell.json
    mv /tmp/shell.json "${shell_json}"
    chmod 644 "${shell_json}"
done
jq -c .dock.pinned "${OMA}/config/omarchy/shell.json"

# Valhalla doesn't preinstall Omarchy's own apps (omacalc, Omawrite, Obsidian,
# web apps …): this switches off the keybindings that would launch them
touch /etc/skel/.local/state/omarchy/preinstalls-removed 2>/dev/null || {
    install -d /etc/skel/.local/state/omarchy
    touch /etc/skel/.local/state/omarchy/preinstalls-removed
}

# Start every workspace in FLOATING mode: titlebars with minimize / maximize /
# close and the dock. Super + L still switches a workspace to tiling/scrolling.
install -d /etc/skel/.local/state/omarchy/workspace-layouts
printf 'o.workspace_mode({ default = "floating" })\n' \
    > /etc/skel/.local/state/omarchy/workspace-layouts/default.lua

# Own layers when the image is rechunked
bash "${CTX}/build_files/component.sh" omarchy "${OMA}"

# Sanity checks
test -f "${OMA}/default/hypr/bootstrap.lua"
test -f "${OMA}/shell/shell.qml"
test -x /usr/bin/omarchy-launch-shell
test -f /etc/skel/.config/hypr/hyprland.lua
grep -q 'omarchy-hyprland-titlebars/titlebars.so' "${OMA}/default/hypr/workspace-modes.lua"
echo "Omarchy ${OMARCHY_VERSION} installed: $(find /usr/bin -maxdepth 1 -name 'omarchy-*' | wc -l) commands, $(ls "${OMA}/themes" | wc -l) themes"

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
echo "${OMARCHY_VERSION}" > "${OMA}/upstream-version"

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

# Omarchy's own launchers (Terminal, Browser, Agent, Activity Monitor) are what
# the dock pins by default. System-wide, so users that predate the image get
# them too – without them the dock only shows the app grid button.
for launcher in applications/omarchy-*.desktop "applications/Activity Monitor.desktop"; do
    [[ -f ${launcher} ]] && install -Dm644 "${launcher}" "/usr/share/applications/${launcher##*/}"
done
test -f /usr/share/applications/omarchy-terminal.desktop

# --- Session / XDG defaults --------------------------------------------------
install -Dm644 default/uwsm/env.d/10-omarchy /usr/share/uwsm/env.d/10-omarchy
install -Dm644 default/environment.d/10-omarchy-fcitx.conf /usr/lib/environment.d/10-omarchy-fcitx.conf
install -Dm644 default/fontconfig/conf.avail/50-omarchy.conf /usr/share/fontconfig/conf.avail/50-omarchy.conf
ln -sfn /usr/share/fontconfig/conf.avail/50-omarchy.conf /etc/fonts/conf.d/50-omarchy.conf
install -Dm644 default/xdg-terminal-exec/hyprland-xdg-terminals.list /usr/share/xdg-terminal-exec/hyprland-xdg-terminals.list
install -Dm644 default/applications/mimeapps.list /usr/share/applications/mimeapps.list
install -Dm644 default/fonts/omarchy/omarchy.ttf /usr/share/fonts/omarchy/omarchy.ttf
for policy in default/polkit/*.policy; do
    [[ -f ${policy} ]] && install -Dm644 "${policy}" "/usr/share/polkit-1/actions/${policy##*/}"
done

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

# Fedora-atomic versions of the commands that would otherwise call pacman
for override in "${CTX}"/build_files/overrides/*; do
    install -Dm755 "${override}" "/usr/bin/${override##*/}"
done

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

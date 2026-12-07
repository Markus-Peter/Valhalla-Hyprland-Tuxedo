#!/usr/bin/bash
# Login screen: SDDM with sddm-astronaut-theme (clock, user + password field,
# session picker, power buttons) in Valhalla's colours, instead of SDDM's
# built-in fallback look.
#
# The login screen must never block an image: if the theme's packages can't be
# installed, or the theme doesn't load in SDDM's test mode, the image keeps the
# plain built-in screen and the build only warns.
set -euxo pipefail

# shellcheck source=../versions.env
source "${CTX}/build_files/versions.env"

THEME=/usr/share/sddm/themes/valhalla
skip() {
    echo "::warning::Login theme not activated: $* – keeping SDDM's built-in screen"
    rm -rf "${THEME}" /etc/sddm.conf.d/20-valhalla-theme.conf
    exit 0
}

# Qt modules the theme imports
dnf5 -y install --setopt=install_weak_deps=False \
    --exclude=kernel --exclude=kernel-core --exclude='kernel-modules*' \
    qt6-qtsvg qt6-qtvirtualkeyboard qt6-qtmultimedia qt6-qtdeclarative ||
    skip "Qt modules not installable"

# Theme source, pinned to a commit
cd /tmp
curl -fsSL -o sddm-theme.tar.gz \
    "https://github.com/Keyitdev/sddm-astronaut-theme/archive/${SDDM_THEME_COMMIT}.tar.gz" ||
    skip "theme download failed"
tar -xzf sddm-theme.tar.gz
SRC="/tmp/sddm-astronaut-theme-${SDDM_THEME_COMMIT}"
[[ -f ${SRC}/Main.qml ]] || skip "unexpected theme archive layout"

# Only the code and icons – not upstream's 14 MB of wallpapers and videos
install -d "${THEME}/Themes" "${THEME}/Backgrounds"
cp -a "${SRC}/Main.qml" "${SRC}/Components" "${SRC}/Assets" "${SRC}/LICENSE" "${THEME}/"
install -m644 "${CTX}/build_files/sddm/valhalla.conf" "${THEME}/Themes/valhalla.conf"
sed -e 's|^Name=.*|Name=Valhalla|' \
    -e 's|^Description=.*|Description=Valhalla login screen (sddm-astronaut-theme)|' \
    -e 's|^ConfigFile=.*|ConfigFile=Themes/valhalla.conf|' \
    -e '/^Screenshot=/d' \
    "${SRC}/metadata.desktop" > "${THEME}/metadata.desktop"
grep -q '^QtVersion=6' "${THEME}/metadata.desktop" || skip "theme is not a Qt 6 theme"

# Background: one of Omarchy's Tokyo Night wallpapers (as JPEG – no WebP plugin
# needed in the greeter). Without it the theme shows its plain background colour.
WALLPAPER=/usr/share/omarchy/themes/tokyo-night/backgrounds/1-winding-road.webp
if [[ -f ${WALLPAPER} ]] && command -v magick >/dev/null &&
    magick "${WALLPAPER}" -resize '3840x2160>' -quality 88 "${THEME}/Backgrounds/valhalla.jpg"; then
    ls -l "${THEME}/Backgrounds/valhalla.jpg"
else
    echo "::warning::login wallpaper not created (${WALLPAPER}) – plain background colour instead"
    rm -f "${THEME}/Backgrounds/valhalla.jpg"
fi

# Load test: SDDM's own greeter in test mode, without a screen. When a theme has
# an error the greeter logs "Fallback to embedded theme"; a theme that loads
# keeps running until the timeout stops it.
# The greeter only writes its log to stderr when stderr is a terminal (otherwise
# it logs to journald, which doesn't exist during the build) – so it runs inside
# a pseudo-terminal here. Without that the log is empty and the test proves
# nothing.
GREETER=$(command -v sddm-greeter-qt6 || true)
[[ -n ${GREETER} ]] || skip "sddm-greeter-qt6 not found"
mkdir -p /tmp/sddm-test-runtime
chmod 700 /tmp/sddm-test-runtime
set +e
XDG_RUNTIME_DIR=/tmp/sddm-test-runtime QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software USER=root \
    python3 -c 'import os, pty, sys; sys.exit(os.waitstatus_to_exitcode(pty.spawn(sys.argv[1:])))' \
    timeout -k 5 20 "${GREETER}" --test-mode --theme "${THEME}" > /tmp/sddm-test.log 2>&1 < /dev/null
rc=$?
set -e
echo "--- sddm-greeter test mode (exit ${rc}; 124 = still running after 20 s) ---"
cat /tmp/sddm-test.log
echo "--- end of greeter output ---"
if grep -q 'Fallback to embedded theme' /tmp/sddm-test.log; then
    skip "the theme failed to load in SDDM's test mode (errors above)"
fi
if ! grep -q "Loading file://${THEME}/Main.qml" /tmp/sddm-test.log; then
    skip "the greeter's log wasn't captured, so the test can't tell whether the theme loads"
fi
if ((rc != 124)); then
    skip "SDDM's greeter stopped on its own in test mode (exit ${rc})"
fi
echo "Login theme loaded in SDDM's test mode without errors"

# Activate
install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/20-valhalla-theme.conf <<'EOF'
[Theme]
Current=valhalla
EOF
# /etc/sddm.conf is read last and would win
if grep -qE '^\s*Current=' /etc/sddm.conf 2>/dev/null; then
    sed -i -E 's/^\s*Current=.*/Current=valhalla/' /etc/sddm.conf
fi
bash "${CTX}/build_files/component.sh" sddm-theme "${THEME}"
echo "Login theme 'valhalla' activated"

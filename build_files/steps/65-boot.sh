#!/usr/bin/bash
# Boot look: the GRUB menu (bigger fonts, logo, theme colours, 7 s) and the
# boot splash (Valhalla logo in white, spinner under it).
# Runs after 60-system.sh, which has copied system_files (logo, GRUB theme,
# valhalla-grub-sync) into the image.
set -euo pipefail

LOGO=/usr/share/valhalla/branding/valhalla-logo.svg
test -f "${LOGO}"

# --- GRUB: fonts big enough for a 2880x1800 laptop screen --------------------
# GRUB's own font is 16 px. grub2-mkfont turns the image's fonts into GRUB's
# format; valhalla-grub-sync copies them to /boot at boot.
dnf5 -y install --setopt=install_weak_deps=False grub2-tools-extra
G=/usr/share/valhalla/grub
install -d "${G}/fonts"
grub2-mkfont -s 36 -o "${G}/fonts/menu.pf2" /usr/share/fonts/adwaita-sans-fonts/AdwaitaSans-Regular.ttf
grub2-mkfont -s 26 -o "${G}/fonts/small.pf2" /usr/share/fonts/jetbrains-mono-fonts/JetBrainsMono-Regular.otf
# The theme names the fonts: they must be exactly these
python3 - "${G}/fonts/menu.pf2" "Adwaita Sans Regular 36" "${G}/fonts/small.pf2" "JetBrains Mono Regular 26" <<'EOF'
import sys
args = sys.argv[1:]
for path, want in zip(args[::2], args[1::2]):
    data = open(path, "rb").read()
    i = data.find(b"NAME")
    name = data[i + 8:i + 8 + int.from_bytes(data[i + 4:i + 8], "big") - 1].decode()
    if name != want:
        sys.exit(f"::error::{path} is '{name}', theme.txt.in expects '{want}'")
    print(f"{path}: {name}")
EOF
grep -q '"Adwaita Sans Regular 36"' "${G}/theme.txt.in"
grep -q '"JetBrains Mono Regular 26"' "${G}/theme.txt.in"
chmod 0755 /usr/libexec/valhalla-grub-sync /usr/libexec/valhalla-grub-colors /usr/share/valhalla/hooks/grub-colors
systemctl enable valhalla-grub-sync.service

# Theme changes repaint the GRUB menu without a password: exactly this helper,
# exactly three colours (the same pattern as Omarchy's own theme helpers)
HEX='[0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]'
cat > /tmp/valhalla-grub.sudoers <<EOF
# Valhalla: the GRUB boot menu follows the Omarchy theme (valhalla-grub-colors)
%wheel ALL=(root) NOPASSWD: /usr/libexec/valhalla-grub-colors ${HEX} ${HEX} ${HEX}
EOF
visudo -cf /tmp/valhalla-grub.sudoers
install -Dm440 /tmp/valhalla-grub.sudoers /etc/sudoers.d/valhalla-grub

# A trial run of the renderer against a scratch /boot proves the theme renders
T=$(mktemp -d)
mkdir -p "${T}/grub2"
sed -e "s#^BOOT=/boot/grub2#BOOT=${T}/grub2#" /usr/libexec/valhalla-grub-sync > "${T}/sync"
bash "${T}/sync"
for f in custom.cfg valhalla/theme.txt valhalla/theme-sb.txt valhalla/logo.jpg valhalla/select_c.jpg valhalla/menu.pf2 valhalla/small.pf2; do
    test -s "${T}/grub2/${f}"
done
# Fedora's signed GRUB reads baseline JPEG only (no PNG, no progressive JPEG)
for f in logo select_c; do
    file "${T}/grub2/valhalla/${f}.jpg" | grep -F 'JPEG image data' | grep -F 'baseline' > /dev/null
done
if grep -n '\.png' "${T}/grub2/valhalla/theme.txt"; then
    echo "::error::theme.txt uses a PNG – Fedora's signed GRUB can't read it and drops the theme"; exit 1
fi
grep -q '^set timeout=7$' "${T}/grub2/custom.cfg"
if grep -n '@[A-Z]*@' "${T}/grub2/valhalla/theme.txt"; then
    echo "::error::theme.txt has unfilled placeholders (above)"; exit 1
fi
grub2-script-check "${T}/grub2/custom.cfg"
rm -rf "${T}"

# --- Boot splash: Valhalla logo in white, Fedora's spinner under it ----------
P=/usr/share/plymouth/themes/valhalla
SPINNER=/usr/share/plymouth/themes/spinner
install -d "${P}"
cp -a "${SPINNER}"/*.png "${P}/"
sed "s/currentColor/#ffffff/g" "${LOGO}" |
    magick -background none -density 400 svg:- -resize 240x240 -depth 8 "PNG32:${P}/watermark.png"
sed -E \
    -e '/^Name\[/d' \
    -e 's/^Name=.*/Name=Valhalla/' \
    -e 's/^Description=.*/Description=Valhalla: Yggdrasil logo with a spinner under it/' \
    -e "s#^ImageDir=.*#ImageDir=${P}#" \
    -e 's/^VerticalAlignment=.*/VerticalAlignment=.74/' \
    -e 's/^WatermarkVerticalAlignment=.*/WatermarkVerticalAlignment=.42/' \
    "${SPINNER}/spinner.plymouth" > "${P}/valhalla.plymouth"
grep -qx 'ModuleName=two-step' "${P}/valhalla.plymouth"
grep -qx "ImageDir=${P}" "${P}/valhalla.plymouth"
plymouth-set-default-theme valhalla
test "$(plymouth-set-default-theme)" = valhalla

# The splash lives in the initramfs: rebuild it (one kernel in the image),
# with the same arguments the base image used (lsinitrd shows them)
mapfile -t kernels < <(ls /usr/lib/modules)
test "${#kernels[@]}" -eq 1
KVER=${kernels[0]}
dracut --reproducible --add ostree --no-hostonly --kver "${KVER}" \
    -f "/usr/lib/modules/${KVER}/initramfs.img"
chmod 0644 "/usr/lib/modules/${KVER}/initramfs.img"
lsinitrd "/usr/lib/modules/${KVER}/initramfs.img" > /tmp/initrd-list.txt
grep -q 'usr/share/plymouth/themes/valhalla/watermark.png' /tmp/initrd-list.txt
grep -q 'etc/plymouth/plymouthd.conf' /tmp/initrd-list.txt
echo "boot splash: valhalla theme in initramfs for ${KVER}"

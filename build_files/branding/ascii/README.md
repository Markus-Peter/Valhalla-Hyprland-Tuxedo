# Valhalla ASCII art

Original artwork for Valhalla (no Omarchy or Fedora marks):

- `about.txt` – the Yggdrasil logo (`system_files/usr/share/valhalla/branding/valhalla-logo.svg`, strokes thickened) converted with `omarchy-transcode-ascii … -w 54 -H 26 -m block`. Shown in the About window (fastfetch).
- `logo.txt` – the same logo at `-w 34 -H 15`, above the VALHALLA wordmark (hand-drawn block letters). Heads Omarchy's terminal screens (`omarchy-show-logo`, updates, owner setup).
- `wordmark.txt` – the VALHALLA block letters alone (input for the screensaver art).
- `screensaver.txt` – the logo and wordmark drawn in characters (0–9, A–F, Greek letters, symbols) for the matrix rain to resolve into; written by `../screensaver-art.py logo.svg wordmark.txt screensaver.txt`. Compiled into the screensaver as its default and installed as `/usr/share/valhalla/branding/screensaver.txt` (what "reset" restores).

40-omarchy.sh installs them as Omarchy's `icon.txt`/`logo.txt` and as the seeded `~/.config/omarchy/branding/{about,screensaver}.txt`. The screensaver's look (smaller characters, theme background, matrix rain with ✓ ✗ • checks, 20 s hold) is `../../screensaver-patch.py` plus `../../overrides/omarchy-launch-screensaver`.

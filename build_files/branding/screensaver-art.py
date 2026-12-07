#!/usr/bin/python3 -I
"""Writes the screensaver art: the Yggdrasil logo and the VALHALLA wordmark,
drawn with characters (not block glyphs), for the matrix rain to resolve into.

  screensaver-art.py <logo.svg> <wordmark.txt> <out.txt>

Sized for 15 px cells (screensaver-patch.py): 42 rows x 138 columns fits a
1080p screen and a 2880x1800 laptop at 200 % (1440x900 logical). Every cell
of the drawing holds a character from CHARS, picked by a fixed sequence so
the file is the same on every build.
"""
import subprocess
import sys

TREE_COLS, TREE_ROWS = 64, 30          # ~ square on screen (cells are ~2.1x taller than wide)
CHARS = "0123456789ABCDEFλΣΔΩΦΨ<>=+*#"

svg, wordmark_txt, out = sys.argv[1:4]

_state = [2026]
def pick(_i):
    # fixed-seed linear congruential generator: looks random, same every build
    _state[0] = (_state[0] * 1103515245 + 12345) % 2**31
    return CHARS[(_state[0] >> 16) % len(CHARS)]

# Tree: rasterise the logo (strokes thickened) to TREE_COLS x TREE_ROWS
logo = open(svg).read().replace("currentColor", "#000000")
logo = logo.replace('stroke-width="4"', 'stroke-width="9"', 1)
logo = logo.replace('stroke-width="2.5"', 'stroke-width="7"').replace('stroke-width="6"/>', 'stroke-width="12"/>')
pbm = subprocess.run(
    ["magick", "-background", "white", "-density", "300", "svg:-", "-resize", f"{TREE_COLS}x{TREE_ROWS}!",
     "-threshold", "60%", "-compress", "none", "pbm:-"],
    input=logo.encode(), capture_output=True, check=True).stdout.decode().split()
assert pbm[0] == "P1"
w, h = int(pbm[1]), int(pbm[2])
bits = pbm[3:]
tree = [["#" if bits[r * w + c] == "1" else " " for c in range(w)] for r in range(h)]

# Wordmark: each half-block of the block-letter wordmark becomes one cell,
# doubled horizontally so letters keep their proportions
rows = [l.rstrip("\n") for l in open(wordmark_txt)]
width = max(len(l) for l in rows)
word = []
for line in rows:
    line = line.ljust(width)
    top = [ch in "█▀" for ch in line]
    bot = [ch in "█▄" for ch in line]
    for half in (top, bot):
        word.append(["#" if on else " " for on in half for _ in (0, 1)])

wcols = len(word[0])
pad = (wcols - TREE_COLS) // 2
art = [[" "] * pad + r for r in tree] + [[]] + word
n = 0
lines = []
for r in art:
    s = []
    for ch in r:
        if ch == "#":
            s.append(pick(n)); n += 1
        else:
            s.append(" ")
    lines.append("".join(s).rstrip())
# drop empty rows the rasteriser left above/below the tree
while lines and not lines[0]:
    lines.pop(0)
open(out, "w").write("\n".join(lines) + "\n")
print(f"{len(lines)} rows x {max(len(l) for l in lines)} cols, {n} characters")

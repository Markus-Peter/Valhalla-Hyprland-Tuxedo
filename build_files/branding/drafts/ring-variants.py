#!/usr/bin/python3
"""Variants of logo A ("branches & roots"): a line tree whose branches and
roots flow out of the trunk in curves and end on a ring.

    ring-variants.py OUTDIR
"""
import math
import pathlib
import sys

C, R = 100, 88   # centre, ring radius


def ring_pt(deg, r=R):
    """Point on the ring; 0 deg = straight up, clockwise."""
    t = math.radians(deg)
    return C + r * math.sin(t), C - r * math.cos(t)


def branch(y0, deg, pull, r=R - 4):
    """Curve from the trunk at height y0 to the ring at angle deg.
    It leaves the trunk vertically (up for the crown, down for roots) and
    bends outward; pull (0..1) is how long it stays near the trunk."""
    x3, y3 = ring_pt(deg, r)
    up = -1 if math.cos(math.radians(deg)) > 0 else 1
    x1, y1 = C, y0 + up * abs(y3 - y0) * pull
    x2, y2 = C + (x3 - C) * 0.35, y3 - up * abs(y3 - y0) * 0.12
    return f"M{C} {y0:.1f} C{x1:.1f} {y1:.1f} {x2:.1f} {y2:.1f} {x3:.1f} {y3:.1f}"


def tree(crown, roots, top, bottom, w, trunk_w=None, extra=""):
    """crown/roots: lists of (y0 on trunk, ring angle, pull). Mirrored left/right."""
    paths = [f'<path d="M{C} {bottom} V{top}" stroke-width="{trunk_w or w}"/>']
    for y0, deg, pull in crown + roots:
        for d in ({deg}, {deg, -deg})[deg not in (0, 180)]:
            paths.append(f'<path d="{branch(y0, d, pull)}"/>')
    return "".join(paths) + extra


def svg(body, w, ring=True, ring_w=None, note=""):
    ring_el = f'<circle cx="{C}" cy="{C}" r="{R}" stroke-width="{ring_w or w}"/>' if ring else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" fill="none" '
            f'stroke="currentColor" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">'
            f"<!-- {note} -->{ring_el}{body}</svg>\n")


V = {}

# A1 – the original idea, cleaned up: five crown branches, five roots
V["a1-classic"] = svg(tree(
    crown=[(112, 52, .55), (98, 28, .6), (84, 0, 0)],
    roots=[(122, 140, .45), (134, 162, .5)],
    top=16, bottom=184, w=4.5, trunk_w=6), 4.5, note="A1 classic")

# A2 – fuller: more, finer branches fanning evenly round the top half
V["a2-full"] = svg(tree(
    crown=[(112, 66, .5), (104, 50, .55), (96, 34, .6), (88, 18, .65), (80, 0, 0)],
    roots=[(120, 124, .4), (128, 140, .45), (136, 156, .5), (144, 170, .5)],
    top=14, bottom=186, w=3, trunk_w=5.5), 3, ring_w=3.5, note="A2 full")

# A3 – branches stop short of the ring: the tree floats inside it
V["a3-floating"] = svg(
    tree(crown=[(116, 58, .5), (100, 32, .6), (86, 0, 0)],
         roots=[(136, 124, .5), (148, 154, .5)], top=30, bottom=170, w=4, trunk_w=6)
    .replace('d="M100 ', 'd="M100 ', 1), 4, ring_w=2.5, note="A3 floating")
# pull every branch tip in by shortening the radius
V["a3-floating"] = svg(
    "".join([f'<path d="M{C} 170 V30" stroke-width="6"/>'] +
            [f'<path d="{branch(y0, d, p, R - 18)}"/>'
             for y0, deg, p in [(112, 58, .5), (98, 32, .6), (124, 140, .45), (136, 164, .5)]
             for d in (deg, -deg)]),
    4, ring_w=2.5, note="A3 floating")

# A4 – nine realms: A1 with a dot where each line meets the ring
tips = [0, 28, -28, 52, -52, 140, -140, 162, -162]
dots = "".join(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="5" fill="currentColor" stroke="none"/>'
               for x, y in (ring_pt(t, R - 4) for t in tips))
V["a4-nine-realms"] = svg(tree(
    crown=[(112, 52, .55), (98, 28, .6), (84, 0, 0)],
    roots=[(122, 140, .45), (134, 162, .5)],
    top=16, bottom=184, w=4, trunk_w=5.5, extra=dots), 4, ring_w=2.5, note="A4 nine realms")

# A5 – by the lake: crown in the upper half, its mirror image below, a water line between
crown = [(96, 62, .5), (82, 36, .6), (70, 0, 0)]
up = "".join(f'<path d="{branch(y0, d, p)}"/>' for y0, deg, p in crown for d in ({deg}, {deg, -deg})[deg != 0])
V["a5-lake"] = svg(
    f'<path d="M{C} 100 V12" stroke-width="5.5"/>{up}'
    f'<g transform="translate(0 200) scale(1 -1)" opacity=".45">'
    f'<path d="M{C} 100 V12" stroke-width="5.5"/>{up}</g>'
    f'<path d="M18 100 H182" stroke-width="2.5"/>', 4, note="A5 lake")

# A6 – open ring: the ring breaks where the trunk and the tap root pass through
gap = 12
def arc(a0, a1):
    x0, y0 = ring_pt(a0); x1, y1 = ring_pt(a1)
    return f'<path d="M{x0:.1f} {y0:.1f} A{R} {R} 0 0 1 {x1:.1f} {y1:.1f}" stroke-width="3"/>'
V["a6-open-ring"] = svg(tree(
    crown=[(118, 60, .5), (104, 36, .55), (92, 16, .6)],
    roots=[(124, 138, .45), (136, 160, .5)],
    top=4, bottom=196, w=4, trunk_w=6) + arc(gap, 180 - gap) + arc(180 + gap, 360 - gap),
    4, ring=False, note="A6 open ring")

out = pathlib.Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
for name, s in V.items():
    (out / f"{name}.svg").write_text(s)
print(" ".join(V))

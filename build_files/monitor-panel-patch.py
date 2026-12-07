#!/usr/bin/env python3
"""Omarchy's Display panel (Super + Ctrl + D) -> more resolutions, labelled.

Upstream offers at most 5 sizes, only those with the proportions of the largest
mode and at least 1080 px tall, labelled "1080p" / "4K". In a VM the largest
mode is often ultrawide (QEMU: 5120x2160), so no 16:9 size is offered at all.

Valhalla offers every mode at least 720 px tall, one per size and whole refresh
rate, labelled "1920x1080@60-16:9", two per row (the list scrolls).

Usage: monitor-panel-patch.py <dir of shell/plugins/panels/monitor>
Every replacement must match exactly once, or the build fails.
"""
import sys
from pathlib import Path

root = Path(sys.argv[1])

MODEL_EDITS = [
    # Option list: every mode, any proportions
    (
        """    if (w > 0 && h > 0) sizes[w + "x" + h] = { w: w, h: h }
  }

  var all = Object.keys(sizes).map(function(key) { return sizes[key] })
  if (all.length === 0) return []
  all.sort(function(a, b) { return b.w * b.h - a.w * a.h || b.w - a.w })

  var native = all[0]
  var aspect = native.w / native.h
  var options = all.filter(function(size) {
    return size.h >= RESOLUTION_MIN_HEIGHT && Math.abs(size.w / size.h - aspect) < 0.01
  }).slice(0, RESOLUTION_LIMIT).map(function(size) { return size.w + "x" + size.h })

  var current = Number(width) + "x" + Number(height)
  if (sizes[current] && options.indexOf(current) < 0) {
    options.push(current)
    options.sort(function(a, b) { return sizes[b].w * sizes[b].h - sizes[a].w * sizes[a].h })
  }
  return options.reverse()
}""",
        """    // Valhalla: one option per size and whole refresh rate (59.94 and 60
    // are the same choice; the exact rate the mode advertises is kept).
    var rate = parseFloat(String(availableModes[i]).split("@")[1])
    if (!(w > 0 && h > 0 && rate > 0)) continue
    var key = w + "x" + h + "@" + Math.round(rate)
    if (!sizes[key] || rate > sizes[key].rate) sizes[key] = { w: w, h: h, rate: rate }
  }

  // Valhalla: every size, whatever its proportions (upstream keeps only the
  // largest mode's, which in a VM is often ultrawide), smallest first.
  var all = Object.keys(sizes).map(function(key) { return sizes[key] })
  var current = Number(width) + "x" + Number(height)
  return all.filter(function(size) {
    return size.h >= VALHALLA_RESOLUTION_MIN_HEIGHT || size.w + "x" + size.h === current
  }).sort(function(a, b) {
    return a.w * a.h - b.w * b.h || a.w - b.w || a.rate - b.rate
  }).map(function(size) {
    return size.w + "x" + size.h + "@" + Number(size.rate.toFixed(2))
  })
}

var VALHALLA_RESOLUTION_MIN_HEIGHT = 720

// Valhalla: the name a size's proportions go by (2560x1080 is sold as 21:9,
// not 64:27), else the exact ratio.
var VALHALLA_ASPECTS = [[16, 9], [16, 10], [4, 3], [5, 4], [3, 2], [5, 3], [21, 9], [32, 9], [17, 9]]

function aspectLabel(w, h) {
  var ratio = w / h
  for (var i = 0; i < VALHALLA_ASPECTS.length; i++) {
    var a = VALHALLA_ASPECTS[i]
    if (Math.abs(ratio - a[0] / a[1]) / ratio < 0.02) return a[0] + ":" + a[1]
  }
  var d = gcd(w, h)
  return (w / d) + ":" + (h / d)
}

// Valhalla: true when the option is the display's mode right now.
function isCurrentResolution(option, width, height, refreshRate) {
  var match = /^(\\d+)x(\\d+)(?:@([\\d.]+))?$/.exec(String(option))
  if (!match || Number(match[1]) !== Number(width) || Number(match[2]) !== Number(height)) return false
  return match[3] === undefined || Math.round(Number(match[3])) === Math.round(Number(refreshRate))
}""",
    ),
    # Labels: "1920x1080@60-16:9"
    (
        """function resolutionLabel(resolution) {
  var match = /^(\\d+)x(\\d+)$/.exec(String(resolution))
  if (!match) return String(resolution)""",
        """function resolutionLabel(resolution) {
  // Valhalla: the whole mode and its proportions, "1920x1080@60-16:9"
  var mode = /^(\\d+)x(\\d+)@([\\d.]+)$/.exec(String(resolution))
  if (mode) return mode[1] + "x" + mode[2] + "@" + Math.round(Number(mode[3])) + "-" + aspectLabel(Number(mode[1]), Number(mode[2]))
  var match = /^(\\d+)x(\\d+)$/.exec(String(resolution))
  if (!match) return String(resolution)""",
    ),
]

PANEL_EDITS = [
    # Two options per row instead of all in one
    (
        "columns: Math.max(1, root.current ? root.current.resolutions.length : 1)",
        "columns: 2  // Valhalla: labels are whole modes, the list wraps",
    ),
    # Highlight by size and refresh rate (options now carry the rate)
    (
        "active: root.current !== null && root.current.current === resolution",
        "active: root.current !== null && Model.isCurrentResolution(resolution, root.current.width, root.current.height, root.current.refreshRate)",
    ),
]


def patch(path, edits):
    text = path.read_text()
    for old, new in edits:
        count = text.count(old)
        if count != 1:
            sys.exit(f"monitor-panel-patch: expected 1 match in {path}, found {count}:\n{old[:200]}")
        text = text.replace(old, new)
    path.write_text(text)
    print(f"patched {path}")


patch(root / "Model.js", MODEL_EDITS)
patch(root / "Panel.qml", PANEL_EDITS)

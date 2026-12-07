#!/usr/bin/python3 -I
"""Valhalla: the texts you see say Valhalla where they mean this system.

Omarchy's interface texts live in default/i18n/<lang>/{cli,menu,shell,
keybindings}.json. The ones below are shown on Valhalla and name Omarchy as the
system ("Super + Space for Omarchy Menu", "Pending Omarchy Updates"); they get
"Valhalla". Texts about Arch-only features (pacman, the Omarchy ISO, snapshots)
never show here and stay as they are. The Learn menu keeps a link to Omarchy's
manual, labelled as such: Valhalla is built on Omarchy (MIT) and says so.

Usage: i18n-patch.py <i18n dir>   (fails if an expected text is missing)
"""
import json
import sys
from pathlib import Path

LANGS = ("en", "de")
# file -> dotted keys whose value gets Omarchy -> Valhalla
RENAME = {
    "cli.json": [
        "firstRun.agentBody", "firstRun.keybindingsBody",
        "ownerSetup.tip.menu", "ownerSetup.tip.themes", "ownerSetup.tip.update",
        "update.needsFreeSpace", "update.alreadyRunning", "migrate.pending",
    ],
    "shell.json": ["bar.pendingUpdates"],
    "menu.json": ["update.omarchy.label"],
}
# keybindings.json is keyed by the English description the Hyprland config
# uses; 40-omarchy.sh renames that description, so the key moves with it
REKEY = {"keybindings.json": {"Omarchy menu": "Valhalla menu"}}
# file -> dotted key -> per-language text
SET = {
    "menu.json": {"learn.omarchy.label": {"en": "Omarchy manual", "de": "Omarchy-Handbuch"}},
}


def locate(data, dotted):
    """(container, key) for a dotted key; keys may themselves contain dots."""
    parts = dotted.split(".")
    node = data
    while parts:
        for n in range(len(parts), 0, -1):
            key = ".".join(parts[:n])
            if isinstance(node, dict) and key in node:
                if n == len(parts):
                    return node, key
                node, parts = node[key], parts[n:]
                break
        else:
            return None, None
    return None, None


def main(root):
    root = Path(root)
    changed = 0
    for lang in LANGS:
        for fname in set(RENAME) | set(SET) | set(REKEY):
            path = root / lang / fname
            data = json.loads(path.read_text())
            for dotted in RENAME.get(fname, []):
                box, key = locate(data, dotted)
                if box is None or not isinstance(box[key], str) or "Omarchy" not in box[key]:
                    sys.exit(f"i18n-patch: {lang}/{fname}: '{dotted}' missing or no longer names Omarchy")
                box[key] = box[key].replace("Omarchy", "Valhalla")
                changed += 1
            for dotted, texts in SET.get(fname, {}).items():
                box, key = locate(data, dotted)
                if box is None:
                    sys.exit(f"i18n-patch: {lang}/{fname}: '{dotted}' missing")
                box[key] = texts[lang]
                changed += 1
            for old, new in REKEY.get(fname, {}).items():
                if old not in data:
                    sys.exit(f"i18n-patch: {lang}/{fname}: '{old}' missing")
                data = {(new if k == old else k): (v.replace("Omarchy", "Valhalla") if k == old else v)
                        for k, v in data.items()}
                changed += 1
            path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    print(f"i18n-patch: {changed} texts in {', '.join(LANGS)}")


if __name__ == "__main__":
    main(sys.argv[1])

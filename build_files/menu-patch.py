#!/usr/bin/python3
"""Valhalla's changes to Omarchy's menu (default/omarchy/omarchy-menu.jsonc).

Omarchy's menu assumes Arch: most Install / Remove entries call pacman or the
AUR, and some Setup / Update entries rebuild the boot loader or initramfs.
On an image-based system those can't work, so every entry is either
  - kept           (works as-is: user-level, or its packages are in the image),
  - re-pointed     (GUI apps → the Flatpak from Flathub, AI CLIs → their
                    official user-level installers),
  - guarded        (shown only when the command it needs is present), or
  - removed        (nothing sensible to do here).

Usage: menu-patch.py <omarchy-menu.jsonc>   (rewritten in place, as JSON)
"""
import json
import re
import sys

PATH = sys.argv[1]


def load_jsonc(text):
    """JSONC → dict: drop // comments (outside strings) and trailing commas."""
    out, i, in_str = [], 0, False
    while i < len(text):
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\":
                out.append(text[i + 1])
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
            out.append(c)
        elif text.startswith("//", i):
            while i < len(text) and text[i] != "\n":
                i += 1
            continue
        else:
            out.append(c)
        i += 1
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", "".join(out)))


menu = load_jsonc(open(PATH, encoding="utf-8").read())
before = len(menu)


def remove(*ids):
    """Remove entries and everything below them."""
    for prefix in ids:
        for key in [k for k in menu if k == prefix or k.startswith(prefix + ".")]:
            del menu[key]


def guard(key, condition):
    """Show the entry only when `condition` (a shell test) succeeds."""
    if key not in menu:
        return
    when = menu[key].get("when")
    menu[key]["when"] = f"{condition} && {{ {when}; }}" if when else condition


def flatpak(install_id, remove_id, app_id):
    """Re-point an Install entry (and its Remove twin) at a Flathub app."""
    if install_id in menu:
        entry = menu[install_id]
        entry["action"] = f"omarchy-launch-floating-terminal-with-presentation 'valhalla-flatpak install {app_id}'"
        entry["disabled"] = f"valhalla-flatpak installed {app_id}"
        entry["description"] = f"Flatpak · {app_id}"
    if remove_id:
        base = menu.get(install_id, {})
        menu[remove_id] = {
            "icon": base.get("icon", ""),
            **({"iconFont": base["iconFont"]} if "iconFont" in base else {}),
            "label": base.get("label", app_id),
            "when": f"valhalla-flatpak installed {app_id}",
            "action": f"omarchy-launch-floating-terminal-with-presentation 'valhalla-flatpak remove {app_id}'",
        }


# --- Install / Remove: Flatpaks for GUI apps ---------------------------------
FLATPAKS = {
    # browsers
    "browser.chrome": "com.google.Chrome",
    "browser.edge": "com.microsoft.Edge",
    "browser.brave": "com.brave.Browser",
    "browser.firefox": "org.mozilla.firefox",
    "browser.zen": "app.zen_browser.zen",
    # services
    "service.bitwarden": "com.bitwarden.desktop",
    "service.dingtalk": "com.alibabainc.dingtalk",
    "service.signal": "org.signal.Signal",
    "service.slack": "com.slack.Slack",
    "service.wechat": "com.tencent.WeChat",
    # editors
    "editor.zed": "dev.zed.Zed",
    "editor.sublime": "com.sublimetext.three",
    "editor.helix": "com.helix_editor.Helix",
    "editor.emacs": "org.gnu.emacs",
    # gaming
    "gaming.retroarch": "org.libretro.RetroArch",
    "gaming.minecraft": "com.mojang.Minecraft",
    "gaming.moonlight": "com.moonlight_stream.Moonlight",
    "gaming.lutris": "net.lutris.Lutris",
    "gaming.heroic": "com.heroicgameslauncher.hgl",
}
for item, app_id in FLATPAKS.items():
    flatpak(f"install.{item}", f"remove.{item}", app_id)

# App store (Bazaar) – installed on first boot; this entry opens it, or
# installs it now if that hasn't happened yet
store = {
    "icon": "󰏓", "label": "App Store (Flatpak)",
    "description": "Bazaar – browse and install apps from Flathub",
    "action": "valhalla-flatpak installed io.github.kolunmi.Bazaar && uwsm-app -- flatpak run io.github.kolunmi.Bazaar || omarchy-launch-floating-terminal-with-presentation 'valhalla-flatpak install io.github.kolunmi.Bazaar'",
}
# first row of the Install menu
menu = {k2: v2 for k, v in menu.items() for k2, v2 in ([(k, v), ("install.store", store)] if k == "install" else [(k, v)])}

# Chromium is part of the image: listed as installed, nothing to remove
if "install.browser.chromium" in menu:
    menu["install.browser.chromium"]["disabled"] = "true"
    menu["install.browser.chromium"]["description"] = "Part of Valhalla"
# VS Code too (RPM in the image, not the Flatpak)
if "install.editor.vscode" in menu:
    menu["install.editor.vscode"]["disabled"] = "true"
    menu["install.editor.vscode"]["description"] = "Part of Valhalla"
    menu["install.editor.vscode"]["action"] = "uwsm-app -- code"
remove("remove.editor.vscode")
# Dropbox too (nautilus-dropbox RPM)
if "install.service.dropbox" in menu:
    menu["install.service.dropbox"]["disabled"] = "true"
    menu["install.service.dropbox"]["description"] = "Part of Valhalla"
    menu["install.service.dropbox"]["action"] = "uwsm-app -- dropbox start -i"
remove("remove.service.dropbox")
# Steam too (native RPM in the image, not the Flatpak – decided 2026-12-07)
if "install.gaming.steam" in menu:
    menu["install.gaming.steam"]["disabled"] = "true"
    menu["install.gaming.steam"]["description"] = "Part of Valhalla"
    menu["install.gaming.steam"]["action"] = "uwsm-app -- steam"
remove("remove.gaming.steam")

# No Flatpak / needs system packages or services → gone
remove(
    "install.package", "install.aur", "install.preinstalls", "install.windows",
    "install.development",          # needs mise – comes with the software phase
    "install.cli",                  # Arch packages only
    "install.terminal",             # terminals don't work sandboxed; foot is built in
    "install.style.font",           # pacman fonts
    "install.ai.desktop",           # no Flatpaks
    "install.browser.brave-origin", "install.browser.ladybird",
    "install.service.1password", "install.service.nordvpn", "install.service.notion",
    "install.service.once", "install.service.tailscale",
    "install.editor.cursor", "install.editor.vim",
    "install.gaming.epic", "install.gaming.battlenet", "install.gaming.tools",
    "install.gaming.xbox-controllers",
    "remove.package", "remove.preinstalls", "remove.factory-reset", "remove.windows",
    "remove.development", "remove.cli", "remove.ai", "remove.dictation",
    "remove.browser.chromium", "remove.browser.brave-origin", "remove.browser.ladybird",
    "remove.service.1password", "remove.service.tailscale",
    "remove.ai.desktop",
    "remove.gaming.epic", "remove.gaming.battlenet", "remove.gaming.tools",
    "remove.gaming.xbox-controllers",
    "remove.security.fingerprint", "remove.security.fido2", "remove.security.sudoless-docker",
)

# --- Install / Remove: AI coding CLIs with official user-level installers -----
original = {k: dict(menu[k]) for k in ("install.ai.cli.claude", "install.ai.cli.opencode") if k in menu}
remove("install.ai.cli")
AI_CLIS = {
    "claude": ("Claude Code", "claude"),
    "opencode": ("OpenCode", "opencode"),
}
for key, (label, command) in AI_CLIS.items():
    icon = original.get(f"install.ai.cli.{key}", {}).get("icon", "")
    menu[f"install.ai.cli.{key}"] = {
        "icon": icon, "iconFont": "omarchy", "label": label,
        "description": "Installs into your home folder",
        "disabled": f"omarchy-cmd-present {command}",
        "action": f"omarchy-launch-floating-terminal-with-presentation 'valhalla-install-ai-cli {key}'",
    }
    menu[f"remove.ai.cli.{key}"] = {
        "icon": icon, "iconFont": "omarchy", "label": label,
        "when": f"omarchy-cmd-present {command}",
        "action": f"omarchy-launch-floating-terminal-with-presentation 'valhalla-install-ai-cli {key} --remove'",
    }
menu.setdefault("remove.ai", {"icon": "󱚤", "label": "AI"})
menu.setdefault("remove.ai.cli", {"icon": "", "label": "CLI"})

# --- Setup --------------------------------------------------------------------
remove(
    "setup.default.dictation",      # dictation comes in a later phase
    "setup.region.edition",         # switches pacman mirrors
    "setup.region.language",        # generates locales the Arch way
    "setup.region.formats",
    "setup.keyboard.input-methods", # installs fcitx5 packages
    "setup.security.fingerprint", "setup.security.fido2",
    "setup.security.sudoless-docker",
    "setup.security.passwordless-login",  # rebuilds initramfs / Limine
    "setup.security.secure-boot",         # Arch boot chain
    "setup.default.editor.plain", "setup.default.editor.cursor",
)
# Setup > Security > Firewall: firewalld's settings window, after SSHD
if "setup.security.sshd" in menu:
    items = list(menu.items())
    at = [k for k, _ in items].index("setup.security.sshd") + 1
    items.insert(at, ("setup.security.firewall", {
        "icon": "\U000f099d",
        "label": "Firewall",
        "description": "firewalld · zones, services, ports",
        "action": "uwsm-app -- firewall-config",
    }))
    menu = dict(items)

# Defaults: only offer what is actually installed (picking a missing one would
# try to install it with pacman)
for b in ("chrome", "brave", "brave-origin", "edge", "firefox", "zen", "ladybird"):
    remove(f"setup.default.browser.{b}")
for t in ("alacritty", "ghostty", "kitty"):
    remove(f"setup.default.terminal.{t}")
for key, command in {
    "neovim": "nvim", "vscode": "code", "zed": "zeditor", "sublime": "subl",
    "helix": "helix", "vim": "vim", "emacs": "emacs",
}.items():
    guard(f"setup.default.editor.{key}", f"omarchy-cmd-present {command}")

# --- Update -------------------------------------------------------------------
remove("update.channel", "update.kernel")   # Omarchy release channels / Arch kernels
if "update.omarchy" in menu:
    menu["update.omarchy"]["label"] = "Valhalla"
    menu["update.omarchy"]["description"] = "Download the newest system image (applied on reboot)"

# --- System / Learn / Trigger -------------------------------------------------
remove("system.snapshots", "learn.herdr-keybindings",
       "trigger.share",                         # LocalSend isn't installed
       "trigger.hardware.hybrid-gpu-on", "trigger.hardware.hybrid-gpu-off")
guard("trigger.capture.text", "omarchy-cmd-present tesseract")
guard("trigger.capture.qr", "omarchy-cmd-present zbarimg")
guard("trigger.capture.screenrecord", "{ omarchy-cmd-present gpu-screen-recorder || omarchy-cmd-present wf-recorder; }")
guard("trigger.capture.color", "omarchy-cmd-present hyprpicker")

# Submenus left without any rows would show up empty
for key in sorted(menu, key=lambda k: -k.count(".")):
    entry = menu[key]
    is_submenu = not any(f in entry for f in ("action", "target", "provider"))
    if is_submenu and not any(k.startswith(key + ".") for k in menu):
        del menu[key]

with open(PATH, "w", encoding="utf-8") as f:
    f.write("// Omarchy's menu as adapted by Valhalla (build_files/menu-patch.py)\n")
    json.dump(menu, f, ensure_ascii=False, indent=1)
    f.write("\n")
print(f"menu-patch: {before} → {len(menu)} entries")

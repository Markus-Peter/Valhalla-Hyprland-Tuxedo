# Release candidate 1 – what changed and how to test it

Written on 2026-12-07 by the Claude session Markus runs in the Claude app (not the one inside the VM). If you are Claude inside the VM: `git pull` first, then work through this list after `sudo bootc upgrade && systemctl reboot`. Fix what you find in this repo (small, clearly-scoped fixes are fine; ask Markus before bigger ones) and tell him the result. Only one session pushes at a time.

Goal: when everything here passes, this build becomes release candidate 1 and the ISO is built from it. The ISO build is **not** part of this change.

## 1. Run the checks

```bash
valhalla-doctor            # two new sections: "Icon set (Valhalla)" and "Stage 2 software"
valhalla-doctor --logs
```

## 2. Valhalla icon set (new default)

What changed: `build_files/icons/valhalla/` holds 160 templates (80 drawings, several icon names each), written by `build_files/icons/valhalla-src/generate.js` from `icons.js` + `render.js`. `40-omarchy.sh` builds `/usr/share/omarchy/icons/valhalla` from Papercraft plus these, and makes `valhalla` the default in `omarchy-icons-current`. A post-boot hook (`/usr/share/valhalla/hooks/icons-refresh`, linked by `valhalla-session`) redraws the icons once after an update.

The drawings are approved by Markus one by one. Don't redraw or restyle them; fix names and wiring only.

Check:

- `omarchy-icons-current` prints `Valhalla`. If it prints something else, Markus picked a set before: `omarchy-icons-set Valhalla`.
- Dock: terminal is a rune stone with `>_`, browser an owl, Claude a spark in a rune ring, Files a filing cabinet, Bazaar a longship.
- The cut-outs are see-through (the prompt in the rune stone, the owl's eyes). They are SVG masks. If an icon shows as a solid blob, the renderer ignores masks: report it, don't work around it silently.
- Switch the theme twice (menu → theme): icons take the new colours, one extra colour at most.
- The app launcher and Nautilus's "Open with" show the same icons.
- The menu's Icons entry (`appearance.icons`) lists Valhalla with a preview sheet.
- An installed app that still shows its own icon: `grep ^Icon= <its .desktop file>`, add that name to `NAMES` in `generate.js`, run `node build_files/icons/valhalla-src/generate.js`, commit the result. Flatpaks use their app ID as the icon name.

## 3. Stage-2 software (`build_files/steps/35-software.sh`)

From Markus's sheet "Package List for agentic OS" (decision "Keep"), same names and sources as Valhalla-COSMIC. Docker and Tailscale come from their own repos (`00-repos.sh`); Handy and Claude desktop are RPMs from GitHub releases and are not fatal for the build if they fail. ydotool is left out on purpose.

Check, and note anything that fails:

| What | Test |
|---|---|
| Groups | `id` lists `docker` and `libvirt` (after one logout/login; `valhalla-groups.service` adds admins at boot) |
| Docker | `docker run --rm hello-world` (starts through `docker.socket`) |
| Podman still works | `podman run --rm quay.io/podman/hello` |
| VMs | `virt-manager` opens and connects to QEMU/KVM; `virsh -c qemu:///system list` (inside a VM this needs nested virtualisation; without it only check that the window opens) |
| Tailscale | `tailscale status` answers ("Logged out" is fine); `systemctl is-active tailscaled` |
| GPU tools | `vulkaninfo --summary`, `nvtop` |
| Compilers | `printf 'int main(){return 0;}' > /tmp/t.c && gcc /tmp/t.c -o /tmp/t && /tmp/t` |
| Coding tools | `shellcheck --version`, `direnv version`, `gdb --version`, `sqlite3 --version`, `git lfs version`, `just --version`, `glow --version` |
| Handy | starts from the launcher; push-to-talk types into a foot window (it types with `wtype`) |
| Claude desktop | starts from the launcher under Hyprland; the Claude web app in the dock (`valhalla-claude`) is unchanged |
| Printing | `hp-setup` exists; `systemctl is-active cups.socket` |
| VPN clients | `nmcli connection add type wireguard` offers the type; OpenVPN/OpenConnect appear in the network settings |
| VM guest tools | in a virt-manager VM: `systemctl is-active qemu-guest-agent` |
| Network with Docker + libvirt | after `docker run`, a libvirt VM still gets network (Docker's firewall rules can block forwarding) |

Not installed: `llama-cpp`. Fedora 45 builds it against ROCm; in the first RC1 build (run 47816774387) it pulled in 20 ROCm packages, 4.8 GiB of the 7.1 GiB stage 2 added, although Markus's list drops ROCm ("Vulkan instead"). `35-software.sh` now excludes ROCm and fails the build if any of it gets in. llama.cpp comes from upstream's Vulkan build instead (pinned in `versions.env` as `LLAMACPP_BUILD` + checksum, installed to `/usr/lib/llama.cpp`, tools linked into `/usr/bin`). Test: `llama-server --version`, `llama-cli --list-devices` (on the laptop it should list the GPU; in a VM with llvmpipe the list is empty).

The build log prints one line with the real cost: `Stage 2: <n> packages, <n> MiB installed`. Put it into `docs/addon-research.md`.

## 4. To verify for the ISO (no change yet)

- After a first login as a **new** user: do `~/Documents`, `~/Downloads`, `~/Pictures` exist? (`xdg-user-dirs` is installed; under Hyprland nothing may start it.) If not, `valhalla-session` should run `xdg-user-dirs-update`.
- GRUB menu: visible for 7 seconds with the logo and theme colours (`valhalla-grub-sync`). Images are JPEG: the signed GRUB has no PNG reader.

## 5. Planned next, not in this build

- ISO build for this image (Titanoboa, like Valhalla-COSMIC-ASUS-ROG), with a real `/mnt` directory in the live variant (otherwise Anaconda aborts with `systemd-tmpfiles … exited with the code 73`), SDDM autologin for the live user, an "Install Valhalla" launcher, the account page shown, minimum password length 3 for the user.
- A fixed image tag (e.g. `rc1`) that the ISO installs.

## Firewall (firewalld) – added after RC1

- `valhalla-doctor` → section "Firewall": all ✓. SSH port closed while the SSH server is off.
- Setup › Security › Firewall opens firewalld's settings window (firewall-config).
- Setup › Security › SSHD: asks for the password, turns SSH on, prints "SSH (port 22) is open, rate limited". `valhalla-firewall status` shows the rich rule `service name="ssh" accept limit value="10/m"`. Remove › SSHD closes it again.
- `omarchy install service sunshine`: installs the Sunshine Flatpak, opens its ports for private networks and Tailscale only (`valhalla-firewall status`), adds "Sunshine Admin", starts Sunshine. `omarchy remove service sunshine` undoes all of it.
- On a system upgraded from an older image: if the doctor still warns that SSH is open, `/etc/firewalld/zones/public.xml` overrides the image; `valhalla-firewall ssh close` fixes it.

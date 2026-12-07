#!/usr/bin/env node
// Writes the Valhalla icon set as Omarchy icon templates:
//   node build_files/icons/valhalla-src/generate.js
// icons.js holds the drawings (approved by Markus on 2026-12-07), render.js
// turns one into an SVG, NAMES says which desktop-entry Icon= names get it.
// Output: build_files/icons/valhalla/<icon name>.svg.tpl – commit the result.
// The colours are Omarchy's icon roles; omarchy-theme-set-icons fills them in
// from the current theme: main + main_end (gradient), mark (the one extra
// colour), shadow.
const fs = require('fs'), path = require('path');
const { ICONS: OWN } = require('./icons.js'), { svg } = require('./render.js');
// Drawings taken over from Valhalla-COSMIC win, so both builds look the same.
const { COSMIC } = require('./cosmic-icons.js');
const ICONS = { ...OWN, ...COSMIC };

// drawing id -> [title, icon names]. An icon name is the Icon= of a desktop
// entry (for Flatpaks that is the app ID). Names Omarchy's Papercraft set uses
// are included, so the Valhalla drawing replaces Papercraft's.
const NAMES = {
  terminal: ['Terminal', ['foot', 'omarchy-terminal']],
  claudecode: ['Claude Code', ['omarchy-agent-claude']],
  claude: ['Claude', ['valhalla-claude', 'claude-desktop', 'claude-desktop-unofficial', 'claude']],
  firefox: ['Firefox', ['firefox', 'org.mozilla.firefox']],
  settings: ['Settings', ['org.gnome.Settings']],
  monitor: ['System monitor', ['btop', 'org.gnome.SystemMonitor', 'nvtop']],
  steam: ['Steam', ['steam', 'com.valvesoftware.Steam']],
  bazaar: ['Bazaar', ['io.github.kolunmi.Bazaar']],
  files: ['Files', ['org.gnome.Nautilus']],
  vscode: ['VS Code', ['vscode', 'code', 'com.visualstudio.code']],
  browser: ['Browser', ['chromium', 'chromium-browser', 'omarchy-browser', 'org.chromium.Chromium']],
  update: ['Software update', ['omarchy-update', 'valhalla-update']],
  neovim: ['Neovim', ['nvim', 'io.neovim.nvim']],
  zed: ['Zed', ['zed', 'dev.zed.Zed']],
  cursor: ['Cursor', ['co.anysphere.cursor', 'cursor']],
  opencode: ['opencode', ['ai.opencode', 'omarchy-agent-opencode', 'opencode']],
  chatgpt: ['ChatGPT', ['chatgpt']],
  podman: ['Podman Desktop', ['io.podman_desktop.PodmanDesktop']],
  docker: ['Docker', ['docker', 'docker-desktop']],
  distrobox: ['Distrobox', ['io.github.dvlv.boxbuddyrs', 'terminal-distrobox-icon']],
  github: ['GitHub Desktop', ['io.github.shiftey.Desktop', 'github-desktop']],
  speech: ['Voice dictation', ['net.mkiol.SpeechNote', 'handy', 'Handy', 'com.pais.handy', 'superwhisper']],
  lmstudio: ['LM Studio', ['lmstudio-bin', 'lm-studio']],
  chrome: ['Google Chrome', ['google-chrome', 'com.google.Chrome']],
  brave: ['Brave', ['brave-desktop', 'brave-browser', 'com.brave.Browser']],
  zen: ['Zen', ['zen-browser', 'app.zen_browser.zen']],
  tor: ['Tor Browser', ['org.torproject.torbrowser-launcher', 'torbrowser']],
  discord: ['Discord', ['discord', 'com.discordapp.Discord', 'omarchy-discord']],
  slack: ['Slack', ['slack', 'com.slack.Slack']],
  signal: ['Signal', ['signal-desktop', 'org.signal.Signal']],
  telegram: ['Telegram', ['org.telegram.desktop', 'telegram']],
  thunderbird: ['Thunderbird', ['thunderbird', 'org.mozilla.Thunderbird', 'net.thunderbird.Thunderbird']],
  zoom: ['Zoom', ['zoom', 'Zoom', 'us.zoom.Zoom']],
  teams: ['Teams', ['microsoft-teams', 'teams-for-linux', 'com.github.IsmaelMartinez.teams_for_linux']],
  writer: ['LibreOffice Writer', ['libreoffice-writer', 'org.libreoffice.LibreOffice.writer']],
  calc: ['LibreOffice Calc', ['libreoffice-calc', 'org.libreoffice.LibreOffice.calc']],
  impress: ['LibreOffice Impress', ['libreoffice-impress', 'org.libreoffice.LibreOffice.impress']],
  onlyoffice: ['ONLYOFFICE', ['org.onlyoffice.desktopeditors', 'onlyoffice-desktopeditors']],
  obsidian: ['Obsidian', ['obsidian', 'md.obsidian.Obsidian']],
  notion: ['Notion', ['com.notion.app.desktop.notion', 'notion']],
  calculator: ['Calculator', ['org.gnome.Calculator']],
  calendar: ['Calendar', ['org.gnome.Calendar']],
  papers: ['Document viewer', ['org.gnome.Papers', 'org.gnome.Evince']],
  bitwarden: ['Bitwarden', ['bitwarden', 'com.bitwarden.desktop']],
  onepassword: ['1Password', ['1password', 'com.onepassword.OnePassword']],
  keepassxc: ['KeePassXC', ['keepassxc', 'org.keepassxc.KeePassXC']],
  vlc: ['VLC', ['vlc', 'org.videolan.VLC']],
  mpv: ['mpv', ['mpv', 'io.mpv.Mpv']],
  spotify: ['Spotify', ['spotify-client', 'spotify', 'com.spotify.Client', 'omarchy-spotify']],
  obs: ['OBS Studio', ['com.obsproject.Studio']],
  kdenlive: ['Kdenlive', ['kdenlive', 'org.kde.kdenlive']],
  gimp: ['GIMP', ['gimp', 'org.gimp.GIMP']],
  inkscape: ['Inkscape', ['org.inkscape.Inkscape', 'inkscape']],
  krita: ['Krita', ['krita', 'org.kde.krita']],
  loupe: ['Image viewer', ['org.gnome.Loupe', 'imv']],
  heroic: ['Heroic', ['heroic', 'com.heroicgameslauncher.hgl']],
  lutris: ['Lutris', ['net.lutris.Lutris', 'lutris']],
  bottles: ['Bottles', ['com.usebottles.bottles']],
  minecraft: ['Minecraft', ['minecraft-launcher', 'com.mojang.Minecraft']],
  retroarch: ['RetroArch', ['com.libretro.RetroArch', 'retroarch']],
  sober: ['Sober', ['org.vinegarhq.Sober']],
  baobab: ['Disk usage', ['org.gnome.baobab']],
  flatseal: ['Flatseal', ['com.github.tchx84.Flatseal']],
  warehouse: ['Warehouse', ['io.github.flattool.Warehouse']],
  screenshot: ['Screenshot', ['satty', 'org.gnome.Screenshot']],
  tcc: ['TUXEDO Control Center', ['tuxedo-control-center']],
  mediawriter: ['Fedora Media Writer', ['org.fedoraproject.MediaWriter', 'mediawriter']],
  disks: ['Disks', ['org.gnome.DiskUtility', 'gnome-disks']],
  virtmanager: ['Virtual Machine Manager', ['virt-manager']],
  remoteviewer: ['Remote viewer', ['virt-viewer', 'remote-viewer']],
  solaar: ['Solaar', ['solaar']],
  printer: ['Printer settings', ['system-config-printer']],
  dropbox: ['Dropbox', ['dropbox', 'com.dropbox.Client']],
  opencadstudio: ['OpenCAD Studio', ['open_cad_studio', 'opencadstudio', 'open-cad-studio', 'OpenCADStudio']],
  gearlever: ['Gear Lever', ['it.mijorus.gearlever']],
  localsend: ['LocalSend', ['localsend', 'org.localsend.localsend_app']],
  appimage: ['AppImage', ['application-vnd.appimage', 'appimagekit']],
  fallback: ['Application', ['application-x-executable']],
  freecad: ['FreeCAD', ['org.freecad.FreeCAD', 'freecad']],
  solidcraft: ['SolidCraft', ['io.tangencylabs.solidcraft', 'solidcraft']],
  mitcad: ['MyCAD', ['mycad', 'MyCAD']],
  cadcraft: ['CADCraft', ['ai.storyteller.cadcraft', 'cadcraft']],
  photocraft: ['PhotoCraft', ['ai.storyteller.photocraft', 'photocraft']],
  lightcraft: ['LightCraft', ['ai.storyteller.lightcraft', 'lightcraft']],
  filmcraft: ['FilmCraft', ['ai.storyteller.filmcraft', 'filmcraft']],
  vectorcraft: ['VectorCraft', ['ai.storyteller.vectorcraft', 'vectorcraft']],
  effectcraft: ['EffectCraft', ['ai.storyteller.effectcraft', 'effectcraft']],
  pdfcraft: ['PdfCraft', ['ai.storyteller.pdfcraft', 'pdfcraft']],
  designcraft: ['DesignCraft', ['ai.storyteller.designcraft', 'designcraft']],
  soundcraft: ['SoundCraft', ['ai.storyteller.soundcraft', 'soundcraft']],
};

const ROLES = { main: '{{ icon_main }}', end: '{{ icon_main_end }}', mark: '{{ icon_mark }}', shadow: '{{ icon_shadow }}', body: 'none', edge: 'none' };
const out = path.join(__dirname, '..', 'valhalla');
fs.mkdirSync(out, { recursive: true });
for (const f of fs.readdirSync(out)) if (f.endsWith('.svg.tpl')) fs.unlinkSync(path.join(out, f));

const missing = Object.keys(ICONS).filter(id => !NAMES[id]), extra = Object.keys(NAMES).filter(id => !ICONS[id]);
if (missing.length || extra.length) throw new Error(`NAMES and icons.js differ: missing ${missing} extra ${extra}`);

const seen = new Map();
let files = 0;
for (const [id, [title, names]] of Object.entries(NAMES)) {
  const opt = ICONS[id][0];
  let body = svg(opt, ROLES, false)
    .replace(/id="g\d+"/, 'id="main"').replace(/url\(#g\d+\)/g, 'url(#main)')
    .replace(/id="m\d+"/, 'id="cut"').replace(/url\(#m\d+\)/g, 'url(#cut)')
    .replace('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">',
      `<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 64 64">\n  <title>${title}</title>\n  <desc>Valhalla icon set: ${opt.n.replace(/ \(your pick\)/, '')}.</desc>\n  `);
  if (/undefined|NaN/.test(body)) throw new Error(`${id}: broken drawing`);
  for (const name of names) {
    if (seen.has(name)) throw new Error(`icon name ${name} used by ${seen.get(name)} and ${id}`);
    seen.set(name, id);
    fs.writeFileSync(path.join(out, `${name}.svg.tpl`), body + '\n');
    files++;
  }
}
console.log(`${Object.keys(NAMES).length} drawings -> ${files} templates in ${out}`);

#!/usr/bin/python3 -I
"""Valhalla's screensaver look, patched into omarchy-screensaver and ttfx.

  screensaver-patch.py <omarchy-screensaver src dir> <ttfx src dir>

- smaller characters: 15 px cells instead of 24 px
- the background is a colour (VALHALLA_SCREENSAVER_BG, hex), not black
- the pinned effect takes extra options (VALHALLA_SCREENSAVER_EFFECT names it,
  VALHALLA_SCREENSAVER_ARGS holds them, whitespace-separated) – used to give
  the matrix rain the theme's colours
- matrix rain: now and then a fallen character becomes a check mark – ✓ pass,
  ✗ fail, • neutral, ! warning, ? skipped – in the colours
  VALHALLA_CHECK_COLORS gives ("<green> <red> <blue> <orange> <purple>", hex);
  unset = no checks
- the finished logo holds 20 s and stays alive: characters fade out, change
  and fade back in place, now and then in a check colour

The launcher (overrides/omarchy-launch-screensaver) sets the variables from
the current theme. Every edit must match exactly once, or the build stops.
"""
import sys
from pathlib import Path


def edit(path, old, new):
    text = path.read_text()
    if text.count(old) != 1:
        sys.exit(f"screensaver-patch: {path.name}: expected text found {text.count(old)}x:\n{old}")
    path.write_text(text.replace(old, new))


ss, ttfx = Path(sys.argv[1]), Path(sys.argv[2])

# --- omarchy-screensaver: cell size, background colour --------------------
raster = ss / "raster.rs"
edit(raster, "const FONT_PX: f32 = 24.0;", "const FONT_PX: f32 = 15.0; // Valhalla: smaller characters")
edit(raster, "fn resolve_monospace_font() -> Result<PathBuf> {", '''/// Valhalla: the screen's background, VALHALLA_SCREENSAVER_BG (hex), else black.
pub fn screen_bg() -> [u8; 3] {
    static BG: std::sync::OnceLock<[u8; 3]> = std::sync::OnceLock::new();
    *BG.get_or_init(|| {
        let hex = std::env::var("VALHALLA_SCREENSAVER_BG").unwrap_or_default();
        let hex = hex.trim_start_matches('#');
        if hex.len() == 6 {
            if let Ok(v) = u32::from_str_radix(hex, 16) {
                return [(v >> 16) as u8, (v >> 8) as u8, v as u8];
            }
        }
        [0; 3]
    })
}

fn resolve_monospace_font() -> Result<PathBuf> {''')
edit(raster, "fill_rect(pixels, width, height, 0, 0, width, height, [0; 3], 255);",
     "fill_rect(pixels, width, height, 0, 0, width, height, screen_bg(), 255);")
edit(raster, "fill_rect(pixels, width, height, x0, y0, x1 - x0, y1 - y0, [0; 3], 255);",
     "fill_rect(pixels, width, height, x0, y0, x1 - x0, y1 - y0, screen_bg(), 255);")
edit(raster, '''                let cell = cells[row as usize * cols as usize + col as usize];''',
     '''                let mut cell = cells[row as usize * cols as usize + col as usize];
                if cell.bg == [0; 3] {
                    cell.bg = screen_bg();
                }''')
edit(raster, "                if cell.bg != [0; 3] {\n                    fill_rect(",
     "                if cell.bg != screen_bg() {\n                    fill_rect(")

# --- omarchy-screensaver: options for the pinned effect --------------------
engine = ss / "engine.rs"
edit(engine, '''    match Cli::try_parse_from(["ttfx", name]) {''', '''    // Valhalla: extra options for the effect VALHALLA_SCREENSAVER_EFFECT names
    let mut argv = vec!["ttfx".to_owned(), name.to_owned()];
    if std::env::var("VALHALLA_SCREENSAVER_EFFECT").ok().as_deref() == Some(name) {
        let extra = std::env::var("VALHALLA_SCREENSAVER_ARGS").unwrap_or_default();
        argv.extend(extra.split_whitespace().map(str::to_owned));
    }
    match Cli::try_parse_from(argv) {''')

# --- omarchy-screensaver: the finished picture stays alive ----------------
# Upstream starts the next round the moment an effect ends. Valhalla keeps the
# resolved logo on screen for HOLD_SECONDS, and its characters keep changing in
# place: one fades out, another fades in – now and then in a check colour
# (VALHALLA_CHECK_COLORS) – then settles back to the logo's colour.
edit(engine, """    pending_frame: Option<String>,
    cols: i32,""", """    pending_frame: Option<String>,
    hold: Hold,
    cols: i32,""")
edit(engine, """            pending_frame: None,
            cols,
            rows,
        })""", """            pending_frame: None,
            hold: Hold::default(),
            cols,
            rows,
        })""")
edit(engine, """        self.pending_frame = None;
        self.running = build_effect(&self.input, &self.options, cols, rows)?;""",
"""        self.pending_frame = None;
        self.hold = Hold::default();
        self.running = build_effect(&self.input, &self.options, cols, rows)?;""")
edit(engine, """    pub fn advance_deferred(&mut self) -> Result<()> {
        self.pending_frame = Some(self.next_frame()?);
        Ok(())
    }""", """    pub fn advance_deferred(&mut self) -> Result<()> {
        // Valhalla: hold the finished picture, alive
        if self.hold.frames > 0 {
            self.hold.frames -= 1;
            self.hold.step(&mut self.cells);
            return Ok(());
        }
        match self.running.effect.next_frame(&mut self.running.ctx) {
            Some(frame) => self.pending_frame = Some(frame),
            None => {
                if let Some(frame) = self.pending_frame.take() {
                    vt::raster(frame.as_bytes(), &mut self.cells, self.cols, self.rows)
                        .map_err(anyhow::Error::msg)?;
                }
                self.running = build_effect(&self.input, &self.options, self.cols, self.rows)?;
                self.hold.start(&self.cells);
                self.hold.step(&mut self.cells);
            }
        }
        Ok(())
    }""")
edit(engine, """    pub fn rasterize_pending(&mut self) -> Result<bool> {
        let Some(frame) = self.pending_frame.take() else {""", """    pub fn rasterize_pending(&mut self) -> Result<bool> {
        if std::mem::take(&mut self.hold.dirty) {
            return Ok(true);
        }
        let Some(frame) = self.pending_frame.take() else {""")
edit(engine, "fn build_effect(input: &str, options: &Options, cols: i32, rows: i32) -> Result<RunningEffect> {", """/// Valhalla: the held picture's characters changing in place.
const HOLD_SECONDS: u32 = 20;
/// On average every character changes once in this many seconds.
const CHANGE_EVERY_SECONDS: f32 = 3.0;
/// Share of changes that light up in a check colour.
const TINT_CHANCE: u64 = 30;
const SYMBOLS: &[char] = &[
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F',
    'λ', 'Σ', 'Δ', 'Ω', 'Φ', 'Ψ', '<', '>', '=', '+', '*', '#',
];

struct Change {
    idx: usize,
    t: u32,
    len: u32,
    to: char,
    tint: [u8; 3],
}

#[derive(Default)]
struct Hold {
    frames: u32,
    dirty: bool,
    base: Vec<Cell>,
    lit: Vec<usize>,
    busy: Vec<bool>,
    changes: Vec<Change>,
    budget: f32,
    rng: u64,
    tints: Vec<[u8; 3]>,
}

fn mix(a: [u8; 3], b: [u8; 3], f: f32) -> [u8; 3] {
    let f = f.clamp(0.0, 1.0);
    let m = |x: u8, y: u8| (f32::from(x) + (f32::from(y) - f32::from(x)) * f).round() as u8;
    [m(a[0], b[0]), m(a[1], b[1]), m(a[2], b[2])]
}

impl Hold {
    fn start(&mut self, cells: &[Cell]) {
        self.frames = HOLD_SECONDS * FRAME_RATE;
        self.base = cells.to_vec();
        self.lit = (0..cells.len()).filter(|&i| cells[i].ch != ' ' && cells[i].ch != '\\0').collect();
        self.busy = vec![false; cells.len()];
        self.changes.clear();
        self.budget = 0.0;
        if self.rng == 0 {
            self.rng = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .map(|d| d.as_nanos() as u64)
                .unwrap_or(0x9e37_79b9_7f4a_7c15)
                | 1;
        }
        self.tints = std::env::var("VALHALLA_CHECK_COLORS")
            .unwrap_or_default()
            .split_whitespace()
            .filter_map(|c| u32::from_str_radix(c.trim_start_matches('#'), 16).ok())
            .map(|v| [(v >> 16) as u8, (v >> 8) as u8, v as u8])
            .collect();
    }

    fn rand(&mut self) -> u64 {
        let mut x = self.rng;
        x ^= x << 13;
        x ^= x >> 7;
        x ^= x << 17;
        self.rng = x;
        x
    }

    fn step(&mut self, cells: &mut [Cell]) {
        if self.base.len() != cells.len() || self.lit.is_empty() {
            return;
        }
        self.dirty = true;
        // start new changes
        self.budget += self.lit.len() as f32 / (CHANGE_EVERY_SECONDS * FRAME_RATE as f32);
        while self.budget >= 1.0 {
            self.budget -= 1.0;
            let r = self.rand();
            let idx = self.lit[(r % self.lit.len() as u64) as usize];
            if self.busy[idx] {
                continue;
            }
            let len = FRAME_RATE / 2 + (self.rand() % u64::from(FRAME_RATE)) as u32;
            let to = SYMBOLS[(self.rand() % SYMBOLS.len() as u64) as usize];
            let (r1, r2) = (self.rand(), self.rand());
            let tint = if !self.tints.is_empty() && r1 % 100 < TINT_CHANCE {
                self.tints[(r2 % self.tints.len() as u64) as usize]
            } else {
                self.base[idx].fg
            };
            self.busy[idx] = true;
            self.changes.push(Change { idx, t: 0, len, to, tint });
        }
        // animate: fade out (40 %), the new character fades in, in its tint
        // (30 %), then eases back to the logo's colour (30 %)
        let bg = crate::raster::screen_bg();
        let mut i = 0;
        while i < self.changes.len() {
            let c = &mut self.changes[i];
            c.t += 1;
            let f = c.t as f32 / c.len as f32;
            let base = self.base[c.idx];
            let cell = &mut cells[c.idx];
            if f < 0.4 {
                cell.ch = base.ch;
                cell.fg = mix(base.fg, bg, f / 0.4);
            } else if f < 0.7 {
                cell.ch = c.to;
                cell.fg = mix(bg, c.tint, (f - 0.4) / 0.3);
            } else {
                cell.ch = c.to;
                cell.fg = mix(c.tint, base.fg, (f - 0.7) / 0.3);
            }
            if c.t >= c.len {
                cell.fg = base.fg;
                self.base[c.idx].ch = c.to;
                self.busy[c.idx] = false;
                self.changes.swap_remove(i);
            } else {
                i += 1;
            }
        }
    }
}

fn build_effect(input: &str, options: &Options, cols: i32, rows: i32) -> Result<RunningEffect> {""")

# upstream's restart path, now unused (advance_deferred handles the end)
edit(engine, "    fn next_frame(&mut self) -> Result<String> {", "    #[allow(dead_code)]\n    fn next_frame(&mut self) -> Result<String> {")

# --- ttfx matrix: check marks in the rain ----------------------------------
matrix = ttfx / "effects" / "matrix.rs"
edit(matrix, "fn set_appearance(ctx: &mut EngineCtx, id: CharId, symbol: &str, colors: ColorPair) {", '''/// Valhalla: now and then a fallen character becomes a check mark – ✓ pass,
/// ✗ fail, • neutral, ! warning, ? skipped – in VALHALLA_CHECK_COLORS
/// ("<green> <red> <blue> <orange> <purple>").
fn valhalla_check(ctx: &mut EngineCtx) -> Option<(&'static str, Color)> {
    static CHECKS: std::sync::OnceLock<Vec<(&'static str, Color)>> = std::sync::OnceLock::new();
    let checks = CHECKS.get_or_init(|| {
        let spec = std::env::var("VALHALLA_CHECK_COLORS").unwrap_or_default();
        let colors: Vec<Color> = spec.split_whitespace().filter_map(|c| parse_color(c).ok()).collect();
        ["✓", "✗", "•", "!", "?"].into_iter().zip(colors).collect()
    });
    if checks.is_empty() || ctx.rng.random() >= 0.05 {
        return None;
    }
    let pick = ((ctx.rng.random() * checks.len() as f64) as usize).min(checks.len() - 1);
    let (symbol, color) = &checks[pick];
    Some((symbol, color.clone()))
}

fn set_appearance(ctx: &mut EngineCtx, id: CharId, symbol: &str, colors: ColorPair) {''')
edit(matrix, '''                    let fg = ctx.rng.choice(rain_colors).clone();
                    set_appearance(ctx, previous_character, &prev_symbol, ColorPair::new(Some(fg), None));''',
     '''                    if let Some((check, color)) = valhalla_check(ctx) {
                        set_appearance(ctx, previous_character, check, ColorPair::new(Some(color), None));
                    } else {
                        let fg = ctx.rng.choice(rain_colors).clone();
                        set_appearance(ctx, previous_character, &prev_symbol, ColorPair::new(Some(fg), None));
                    }''')
print("screensaver-patch: applied")

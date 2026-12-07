#!/usr/bin/python3 -I
"""Valhalla's screensaver look, patched into omarchy-screensaver and ttfx.

  screensaver-patch.py <omarchy-screensaver src dir> <ttfx src dir>

- smaller characters: 15 px cells instead of 24 px
- the background is a colour (VALHALLA_SCREENSAVER_BG, hex), not black
- the pinned effect takes extra options (VALHALLA_SCREENSAVER_EFFECT names it,
  VALHALLA_SCREENSAVER_ARGS holds them, whitespace-separated) – used to give
  the matrix rain the theme's colours
- matrix rain: now and then a fallen character becomes a check mark – ✓ pass,
  ✗ fail, • neutral – in the colours VALHALLA_CHECK_COLORS gives
  ("<green> <red> <blue>", hex); unset = no checks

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

# --- omarchy-screensaver: hold the finished picture -----------------------
# Upstream starts the next round the moment an effect ends; Valhalla keeps the
# resolved logo on screen for HOLD_SECONDS first.
edit(engine, """    pending_frame: Option<String>,
    cols: i32,""", """    pending_frame: Option<String>,
    last_frame: Option<String>,
    hold_frames: u32,
    cols: i32,""")
edit(engine, """            pending_frame: None,
            cols,
            rows,
        })""", """            pending_frame: None,
            last_frame: None,
            hold_frames: 0,
            cols,
            rows,
        })""")
edit(engine, """    fn next_frame(&mut self) -> Result<String> {
        match self.running.effect.next_frame(&mut self.running.ctx) {
            Some(frame) => Ok(frame),
            None => {""", """    fn next_frame(&mut self) -> Result<String> {
        // Valhalla: hold the finished picture before the next round
        const HOLD_SECONDS: u32 = 20;
        if self.hold_frames > 0 {
            self.hold_frames -= 1;
            if let Some(frame) = &self.last_frame {
                return Ok(frame.clone());
            }
        }
        match self.running.effect.next_frame(&mut self.running.ctx) {
            Some(frame) => {
                self.last_frame = Some(frame.clone());
                Ok(frame)
            }
            None if self.hold_frames == 0 && self.last_frame.is_some() => {
                self.hold_frames = HOLD_SECONDS * FRAME_RATE;
                self.running = build_effect(&self.input, &self.options, self.cols, self.rows)?;
                Ok(self.last_frame.clone().unwrap())
            }
            None => {""")

# --- ttfx matrix: check marks in the rain ----------------------------------
matrix = ttfx / "effects" / "matrix.rs"
edit(matrix, "fn set_appearance(ctx: &mut EngineCtx, id: CharId, symbol: &str, colors: ColorPair) {", '''/// Valhalla: now and then a fallen character becomes a check mark – ✓ pass,
/// ✗ fail, • neutral – in VALHALLA_CHECK_COLORS ("<green> <red> <blue>").
fn valhalla_check(ctx: &mut EngineCtx) -> Option<(&'static str, Color)> {
    static CHECKS: std::sync::OnceLock<Vec<(&'static str, Color)>> = std::sync::OnceLock::new();
    let checks = CHECKS.get_or_init(|| {
        let spec = std::env::var("VALHALLA_CHECK_COLORS").unwrap_or_default();
        let colors: Vec<Color> = spec.split_whitespace().filter_map(|c| parse_color(c).ok()).collect();
        if colors.len() != 3 {
            return Vec::new();
        }
        vec![("✓", colors[0].clone()), ("✗", colors[1].clone()), ("•", colors[2].clone())]
    });
    if checks.is_empty() || ctx.rng.random() >= 0.05 {
        return None;
    }
    let pick = ((ctx.rng.random() * 3.0) as usize).min(2);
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

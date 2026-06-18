# STEP 7-2 — Sakura Shader UV Tuning + F5 Verification

**Vibe target:** [@PureFlow.Aesthetic](https://www.youtube.com/@PureFlowAesthetic) — soft morning light, gentle sakura drift, healing lo-fi (never arcade/neon intensity).

---

## Calibrated UV (ryokan_bg.png 1280×720)

Scanned via `tools/diag_sakura.gd` on 2026-06-18:

| Window | vec4 (x0, y0, x1, y1) | Screen region |
|--------|------------------------|---------------|
| win1 (left) | `(0.118, 0.083, 0.289, 0.611)` | Left shoji |
| win2 (center) | `(0.414, 0.083, 0.586, 0.611)` | Center shoji |
| win3 (right) | `(0.711, 0.083, 0.852, 0.611)` | Right shoji |

**Source of truth:** `themes/japanese_ryokan/data/sakura_uv.gd` → applied at runtime to shader uniforms.

**Re-calibrate when:** `ryokan_bg.png` is replaced (AI art). Run diag → paste into `sakura_uv.gd`.

```powershell
$g = "C:\Users\hhong\Downloads\godot46_extracted\Godot_v4.6.3-stable_win64_console.exe"
cd C:\Users\hhong\projects\SerenityRyokanGarden
& $g --headless -s res://tools/diag_sakura.gd
& $g --headless -s res://tools/diag_sakura.gd -- --validate
& $g --headless -s res://tools/test_sakura_uv.gd
```

---

## PureFlow.Aesthetic tuning values

| Parameter | Value | Intent |
|-----------|-------|--------|
| `fall_speed` | 0.028 | Slow meditative drift |
| `sway` | 0.006 | Subtle breeze, not storm |
| `strength_day` | 0.38 | Visible but soft on shoji |
| `strength_night` | 0.22 | Twilight dim (onsen mood) |
| `petal_tint` | `(1.08, 0.86, 0.93)` | Warm sakura pink |
| `feather_x/y` | 0.014 / 0.018 | Soft panel edge fade |
| CPUParticles amount | 72 | Lighter than cyberpunk rain |
| Mist alpha | 0.03 | Barely-there steam |

---

## F5 Verification Guide

### Launch

1. Open project in Godot 4.6.3
2. Press **F5** (default scene: `scenes/Main.tscn`)
3. Confirm default theme = **Serenity Ryokan Garden** (not cyberpunk)

### Visual checklist (ryokan / PureFlow)

Mark each after 30–60 seconds of observation:

- [ ] **A. Shoji mask** — Sakura petals visible **only** inside 3 bright window panels; no petals on wood beams or tatami floor
- [ ] **B. Panel alignment** — Petals do not spill past dark cedar frames (left/center/right edges clean)
- [ ] **C. Drift speed** — Falling motion feels slow/calm (compare: switch to 🏯 cyberpunk → rain should feel faster/heavier)
- [ ] **D. Color mood** — Pink tint is warm cream-sakura, not hot magenta or neon
- [ ] **E. CPUParticles** — Occasional soft petals across upper screen; count feels light (not blizzard)
- [ ] **F. Mist** — Faint haze near lower garden/engawa zone; almost subliminal
- [ ] **G. Backdrop** — `ryokan_bg.png` loads (washi + 3 shoji + tatami band); no flat brown fallback
- [ ] **H. YT button** — Left bar shows `▶ PureFlow.Aesthetic`; popup has Channel / 8h / Live / Subscribe
- [ ] **I. Theme switch** — 🏯 → Cozy Neon Rain Cafe → rain on windows returns; switch back → sakura returns
- [ ] **J. Snapshot** — 📸 saves `user://my_serenity_ryokan.png` with ryokan caption (@PureFlowAesthetic)

### Quick debug (in-editor)

If petals misaligned after new `ryokan_bg.png`:

1. Run `diag_sakura.gd` (commands above)
2. Update `SHOJI_WINS` in `sakura_uv.gd`
3. F5 again — no code change in shader string needed (uniforms drive rects)

### Regression (headless)

```powershell
& $g --headless -s res://tools/test_sakura_uv.gd
& $g --headless -s res://tools/test_theme_manager.gd
```

Both should print `PASS`.

---

## Pass / Fail criteria

| Result | Action |
|--------|--------|
| **PASS** | Petals confined to 3 shoji panels, PureFlow-soft intensity, theme switch OK |
| **UV FAIL** | Re-run diag, update `sakura_uv.gd`, reduce `feather` if hard edges |
| **TOO STRONG** | Lower `strength_day` to 0.30, reduce `SakuraParticles.amount` to 48 |
| **TOO WEAK** | Raise `strength_day` to 0.45 max (never above 0.5 — breaks healing vibe) |
| **WRONG THEME** | Check `ThemeManager.DEFAULT_THEME_ID` = `japanese_ryokan` |

---

## Files touched (STEP 7-2)

| File | Role |
|------|------|
| `themes/japanese_ryokan/data/sakura_uv.gd` | UV rects + PureFlow shader tuning |
| `themes/japanese_ryokan/scripts/ryokan_background.gd` | Shader + particles + day/night strength |
| `tools/diag_sakura.gd` | BG scan + validate |
| `tools/test_sakura_uv.gd` | Headless UV alignment test |
# SerenityRyokanGarden — STEP 1 Blueprint
> Grok Build Master Orchestrator · Agent 1+2+3 통합 · 2026-06-18
> Reference parity: `CozyNeonRainCafe` (60 nodes / 53 decor / 24 tracks / CONTINUE.md / web export)

---

## Executive Summary

| Dimension | CozyNeonRainCafe (baseline) | SerenityRyokanGarden (target) |
|-----------|----------------------------|-------------------------------|
| Theme | Cyberpunk neon rain café | Japanese ryokan + zen garden + matcha |
| Music | 24 lofi (Vol.1/2) | 24 wa-lofi healing (Morning Garden / Evening Onsen) |
| Particles | Window rain shader (4 UV rects) | Sakura petal shader (3 shoji UV rects) |
| Tech tree | 60 nodes / 5 branches | 60 nodes / 5 branches (matcha/garden/onsen/season/omotenashi) |
| Decor | 53 | 53+ (10 MVP prompts in Step 1) |
| YT | @NeonRainRefuge (single link) | @SerenityHealingJP (4-link popup + 8h export) |
| DLC | 2 packs | 5 seasonal packs ($2.99–$4.99) |
| Cyberpunk | — | **유지** (ThemeManager `cyberpunk` theme, zero regression) |

**Architecture decision (Agent 1 vs Agent 3 합의):**
- **Repo:** `SerenityRyokanGarden` — CozyNeonRainCafe **fork** (별도 repo)
- **CozyNeonRainCafe master:** cyberpunk 전용, 독립 유지보수
- **ThemeManager:** fork 내부에서 `cyberpunk` + `japanese_ryokan` 듀얼 테마 (엔진 공유, cherry-pick fixes)
- **Primary ship target:** `japanese_ryokan` (itch JA 페이지, healing YT)

---

## 7-Step Loop Engineering Roadmap

| Step | Name | Status |
|------|------|--------|
| **1** | **Blueprint** (this doc) | ✅ NOW |
| 2 | Scaffold (ThemeManager + folder tree + autoloads) | NEXT |
| 3 | Cyberpunk migration (zero regression) | |
| 4 | Ryokan MVP (bg + 10 decor + 12 tracks + 20 nodes) | |
| 5 | Full content (60 nodes / 53 decor / 24 tracks) | |
| 6 | YT + 8h export + Premium DLC wiring | |
| 7 | Web export + itch.io JA + F5 verification | |

---

## 1. Repository Structure (Agent 1)

```
SerenityRyokanGarden/
├── CONTINUE.md
├── README.md
├── project.godot
├── icon.png
│
├── addons/maaacks_music_controller/
│
├── docs/
│   ├── BLUEPRINT_STEP1.md          ← this file
│   └── ARCHITECTURE_THEMES.md
│
├── export/
│   ├── package_itch.ps1            → SerenityRyokanGarden_itch.zip
│   └── web/
│
├── scenes/
│   ├── Main.tscn
│   ├── ThemeBackground.tscn        # facade → active theme bg
│   ├── ThemePickerUI.tscn          # 🏯 / 🌧️ switcher
│   ├── MusicPlayer.tscn            # + YTLinksBtn
│   └── … (OrderUI, DecorUI, TechTreeUI, …)
│
├── scripts/
│   ├── theme_manager.gd            # ★ autoload FIRST
│   ├── theme_definition.gd         # Resource class
│   ├── theme_background.gd
│   ├── decor_catalog.gd            # delegates to ThemeManager
│   ├── tech_tree.gd                # thin facade
│   ├── save_manager.gd             # v4 per-theme namespaces
│   ├── locale.gd
│   ├── music_player.gd             # YT popup + visualizer
│   └── …
│
├── themes/
│   ├── cyberpunk/                  # migrated CozyNeonRainCafe (unchanged behavior)
│   │   ├── theme.tres
│   │   ├── data/tech_tree_nodes.gd
│   │   ├── scenes/CyberpunkBackground.tscn
│   │   ├── scripts/cyberpunk_background.gd
│   │   ├── sprites/ + resources/decor/ + audio/
│   │   └── marketing/
│   │
│   └── japanese_ryokan/            # ★ primary new content
│       ├── theme.tres
│       ├── data/
│       │   ├── tech_tree_nodes.gd
│       │   ├── decor_premium_packs.gd
│       │   ├── starter_ids.gd
│       │   └── locale_overlay.gd
│       ├── scenes/RyokanBackground.tscn
│       ├── scripts/ryokan_background.gd
│       ├── scripts/particles/sakura_rain.gdshader
│       ├── sprites/ryokan_bg.png, sakura_petals_tile.png, decor/
│       ├── resources/decor/
│       ├── audio/healing_track_01..24.ogg
│       └── marketing/
│
└── tools/
    ├── capture_cafe.gd             # --theme flag
    ├── diag_sakura.gd              # shoji UV scan
    ├── youtube_export.gd           # 8h ffmpeg mix
    ├── gen_decor_tres.py           # --theme japanese_ryokan
    ├── test_theme_manager.gd
    ├── test_save_migration_v4.gd
    └── (7 existing test scripts from fork)
```

### project.godot autoload order

```ini
ThemeManager="*res://scripts/theme_manager.gd"    ; MUST be first
DecorCatalog="*res://scripts/decor_catalog.gd"
TechTree="*res://scripts/tech_tree.gd"
SaveManager="*res://scripts/save_manager.gd"
Locale="*res://scripts/locale.gd"
AdManager="*res://scripts/ad_manager.gd"
AchievementManager="*res://scripts/achievement_manager.gd"
RecipeBook="*res://scripts/recipe_book.gd"
ProjectMusicController="*uid://r5t485lr3p7t"
```

---

## 2. ThemeManager.gd Design (Agent 1)

### Core API

```gdscript
# scripts/theme_manager.gd
extends Node

signal theme_changing(old_id: String, new_id: String)
signal theme_changed(theme_id: String)
signal theme_ready(theme_id: String)

const THEME_CYBERPUNK := "cyberpunk"
const THEME_JAPANESE_RYOKAN := "japanese_ryokan"
const DEFAULT_THEME_ID := THEME_JAPANESE_RYOKAN  # ship default

# Path resolvers
func get_active_id() -> String
func get_decor_dir() -> String
func get_track_path(track_id: String) -> String
func get_albums() -> Array
func get_background_scene() -> PackedScene
func get_particle_profile_id() -> String  # "neon_rain" | "sakura_rain"
func get_tech_nodes() -> Dictionary
func get_tech_branches() -> Dictionary
func get_premium_packs() -> Dictionary
func get_youtube_url() -> String
func get_8h_mix_url() -> String
func get_live_url() -> String
func get_subscribe_url() -> String
func set_theme(theme_id: String, persist: bool = true) -> bool
```

### ThemeDefinition resource (`scripts/theme_definition.gd`)

Per-theme `theme.tres` fields: `id`, `decor_resources_dir`, `tech_tree_data_script`, `background_scene`, `audio_dir`, `albums`, `particle_profile_id`, `starter_decor_ids`, `youtube_channel_url`, `youtube_8h_video_id`, `snapshot_filename`, `boot_splash_color`.

### Save v4 (per-theme isolation)

```json
{
  "save_version": 4,
  "active_theme": "japanese_ryokan",
  "locale": "ja",
  "global": { "yt_clicks": 0, "achievements": [], "invited": false },
  "themes": {
    "cyberpunk": { "...entire v3 cafe progress..." },
    "japanese_ryokan": { "...fresh starter..." }
  }
}
```

Legacy `user://cafe_save.json` → auto-import into `themes.cyberpunk` on first launch.

### Manager delegation

| Manager | Delegates to ThemeManager |
|---------|--------------------------|
| DecorCatalog | `get_decor_dir()`, `get_premium_packs()`, reload on `theme_changed` |
| TechTree | `get_tech_nodes()`, `get_tech_branches()`, `get_track_paths()` |
| SaveManager | per-theme flush/hydrate, v4 migration |
| Locale | `apply_theme_overlay()` |
| music_player | `get_albums()`, `get_track_path()`, YT URLs |
| ThemeBackground | `get_background_scene()` swap on theme change |

---

## 3. Ten Decor AI Prompts × 2 (Agent 2)

> **Higgsfield MCP:** 현재 미연결 — 아래 Higgsfield 프롬프트를 수동 실행.
> **Pipeline:** generate → remove_background → `themes/japanese_ryokan/sprites/decor/` → `godot --editor --quit` → `gen_decor_tres.py`

### 1. Chabudai (Low Table)
**Grok Imagine:** A low Japanese chabudai table seen from a slight three-quarter angle, warm honey-toned cedar wood with subtle grain, four short cylindrical legs, clean minimalist silhouette. Soft morning light from the left, gentle shadow beneath. Cozy idle-game sprite aesthetic, painterly but crisp edges, no background clutter.

**Higgsfield:** `Japanese chabudai low dining table, honey cedar wood, 4 short legs, 3/4 view, cozy game sprite, soft cel shading, warm morning light, isolated subject, transparent background PNG, 1:1 aspect ratio, 256px game asset style, no text, no watermark` — model: `nano_banana_2`, remove_background: true

### 2. Tatami Mat
**Grok Imagine:** A single rectangular tatami mat with tight woven straw texture and dark green fabric border edging, viewed from a gentle top-down angle. Muted natural colors, soft ambient lighting, subtle shadow on one corner. Designed as a placeable floor tile sprite for a zen ryokan game.

**Higgsfield:** `Single tatami mat floor tile, woven straw texture, dark green fabric border, slight top-down angle, Japanese ryokan interior, game sprite asset, soft shadows, transparent PNG, 1:1 aspect, pixel-crisp edges, isolated, no background`

### 3. Shoji Screen
**Grok Imagine:** A tall folding shoji screen panel with translucent rice-paper panels in a dark cedar wood frame, soft backlight glowing through the paper. Front-facing view with thin vertical grid lines, serene and minimal. Warm cream and brown palette for a healing Japanese garden café game.

**Higgsfield:** `Japanese shoji screen room divider, rice paper panels, dark wood frame, soft backlit glow, front view, vertical grid lines, zen ryokan decor sprite, transparent background, 1:1 aspect ratio, game asset, clean edges, no environment`

### 4. Stone Lantern (Ishi-doro)
**Grok Imagine:** A classic Japanese stone garden lantern with mossy grey granite texture, square base, tapered column, and curved roof cap. Slight three-quarter view, tiny warm amber glow inside the light chamber. Weathered but elegant, suitable as a small garden decor sprite.

**Higgsfield:** `Japanese stone lantern ishi-doro, mossy grey granite, warm amber inner glow, 3/4 view, zen garden decor, game sprite style, soft ambient light, transparent PNG, 1:1 aspect, isolated object, no background, no text`

### 5. Koi Pond Edge
**Grok Imagine:** A curved wooden deck edge overlooking a koi pond, showing weathered timber planks, one orange-and-white koi fish visible in rippling blue-green water below. Top-down oblique angle, lily pad and a single ripple ring. Calm, painterly game sprite for ryokan garden placement.

**Higgsfield:** `Koi pond wooden deck edge section, weathered timber planks, orange white koi fish in water, lily pad, gentle ripples, oblique top-down view, Japanese garden game sprite, transparent PNG, 1:1 aspect ratio, cozy healing aesthetic`

### 6. Matcha Whisk (Chasen)
**Grok Imagine:** A bamboo matcha whisk with fine radial tines, resting beside a small ceramic chawan bowl with frothy green matcha. Overhead three-quarter still-life composition, warm wood surface beneath. Delicate, intimate café prop for a Japanese tea house idle game.

**Higgsfield:** `Bamboo matcha whisk chasen with ceramic chawan bowl, frothy green matcha, overhead 3/4 still life, warm wood surface, Japanese tea ceremony prop, game decor sprite, transparent background PNG, 1:1 aspect, soft natural lighting`

### 7. Bonsai
**Grok Imagine:** A miniature Japanese black pine bonsai in a shallow oval ceramic pot, twisted trunk and layered needle clusters, moss on the soil surface. Slight low-angle view emphasizing craftsmanship. Soft diffused daylight, serene and balanced composition for zen garden game decor.

**Higgsfield:** `Japanese black pine bonsai tree, shallow oval ceramic pot, moss soil, twisted trunk, layered foliage, low angle view, zen garden decor sprite, game asset style, transparent PNG, 1:1 aspect ratio, soft daylight, isolated`

### 8. Mini Torii Gate
**Grok Imagine:** A small vermillion miniature torii gate with two upright posts and curved kasagi top beam, subtle wood grain and faded paint texture. Front-facing, standing on a tiny stone base with one moss patch. Iconic shrine accent for a ryokan garden placement sprite.

**Higgsfield:** `Miniature vermillion torii gate, curved top beam, stone base with moss, front view, Japanese shrine garden decor, game sprite asset, slightly weathered paint, transparent background, 1:1 aspect ratio, clean silhouette`

### 9. Paper Lantern (Chōchin)
**Grok Imagine:** A round red-and-white paper lantern hanging from a thin cord, soft internal glow casting warm light on the crinkled paper surface. Slight sway implied, blank panels without text. Evening ryokan atmosphere, cozy healing game hanging decor sprite.

**Higgsfield:** `Japanese paper lantern chochin, red and white crinkled paper, warm inner glow, hanging cord, blank panels no text, evening ryokan decor, game sprite, transparent PNG, 1:1 aspect, soft cel shading, isolated`

### 10. Zen Rock Garden Rake
**Grok Imagine:** A wooden zen garden rake with long handle and wide tooth head, resting on raked white gravel with concentric wave patterns. Top-down oblique view, one smooth grey stone nearby. Meditative still-life prop for a Japanese rock garden game item.

**Higgsfield:** `Zen rock garden rake on white raked gravel, concentric wave patterns, smooth grey stone, wooden handle wide tooth head, oblique top-down view, karesansui garden decor sprite, transparent PNG, 1:1 aspect ratio, game asset`

---

## 4. YouTube Integration — Full Code Plan (Agent 2)

### Brand URLs (configurable in `themes/japanese_ryokan/theme.tres`)

| Key | Default | Notes |
|-----|---------|-------|
| Channel | `https://www.youtube.com/@SerenityHealingJP` | ⚠ 실제 채널 핸들로 교체 필요 |
| 8h Mix | `watch?v={youtube_8h_video_id}` | 업로드 후 ID 설정 |
| Live | `{channel}/live` | 24h 라이브 고정 |
| Subscribe | `{channel}?sub_confirmation=1` | 원클릭 구독 |

### music_player.gd enhancements

- `$YTLinksBtn` → PopupPanel with 4 buttons (Channel / 8h Mix / Live / Subscribe)
- Each click: `SaveManager.record_yt_click()` + `AchievementManager.evaluate()`
- Visualizer: CozyNeonRainCafe spectrum approach, HSV `0.94` (sakura pink) instead of `0.78` (neon purple)
- Albums: `Vol.1 · Morning Garden` / `Vol.2 · Evening Onsen`

### tools/youtube_export.gd

```
healing_track_01..24.ogg → concat cycle → stream_loop 28800s → SerenityRyokanGarden_8h_mix.mp3
Optional: ambience_garden_rain.ogg layer (healing_auto audio_layering pattern)
Output: user://youtube_export/
```

### Locale keys (EN/KO/JA)

`YT_MENU_BTN`, `YT_CHANNEL`, `YT_8H_MIX`, `YT_LIVE`, `YT_SUBSCRIBE`, `ACH_yt_supporter`

### Achievement

`yt_supporter` — reward 25 coins on first YT link click

---

## 5. Five Premium DLC Packs (Agent 3)

| pack_id | EN | JA | Price | Decor | Menus |
|---------|----|----|-------|-------|-------|
| `sakura_spring` | Sakura Spring Pack | 桜の春パック | $2.99 | 10 | sakura_latte, hanami_dango, sakura_mochi |
| `momiji_autumn` | Maple Autumn Pack | 紅葉の秋パック | $2.99 | 10 | hojicha_latte, kuri_manju, wagashi_set |
| `onsen_twilight` | Twilight Onsen Pack | 湯けむりの夕パック | $3.99 | 11 | yuzu_onsen_tea, onsen_manju, amazake |
| `tea_ceremony` | Tea Ceremony Pack | 茶道の間パック | $3.99 | 12 | koicha, usucha, wagashi_nerikiri |
| `snow_garden` | Winter Snow Garden Pack | 雪庭の静寂パック | $4.99 | 12 | oshiruko, yudofu, shirokoicha |
| **bundle** | All DLC Bundle | 全DLCバンドル | **$14.99** | 55 | 15 |

**Rules:** Premium decor `is_premium=true`, excluded from gold tech tree. `SaveManager.own_pack(pack_id)` bulk unlocks.

---

## 6. Git Fork & Branch Strategy (Agent 3)

### Fork procedure

```powershell
# GitHub: Fork CozyNeonRainCafe → SerenityRyokanGarden
git clone https://github.com/hhong0218/SerenityRyokanGarden.git
cd SerenityRyokanGarden
git remote add upstream https://github.com/hhong0218/CozyNeonRainCafe.git
git checkout -b feat/japanese-ryokan-theme
```

### Branch map

| Branch | Scope |
|--------|-------|
| `feat/japanese-ryokan-theme` | ThemeManager + asset relocation + RyokanBackground |
| `feat/tea-ceremony-tech-tree` | 60-node matcha/onsen/garden tree |
| `feat/yt-integration` | YT popup + youtube_export.gd + 24 tracks |
| `feat/premium-dlc-packs` | 5 PREMIUM_PACKS + own_pack() |
| `feat/itch-ja-page` | export + JA metadata |
| `fix/*` | Cherry-picked engine fixes from upstream |

### Merge policy (mirror CozyNeonRainCafe)

master 병합 = F5 3종 검증 + headless 9 tests green + **사용자 명시 승인**

### Upstream sync

```bash
git fetch upstream
git cherry-pick <sha>   # save_manager, visualizer, rain shader pattern only
# upstream master wholesale merge 금지
```

---

## 7. itch.io Japanese Page (Agent 3)

**Title:** 静寂の旅館庭園 — Serenity Ryokan Garden  
**Slug:** `serenity-ryokan-garden`  
**Tagline:** 雨音と抹茶の香りに包まれる、癒しの和風ローファイ旅館シミュレーション。

**Embed:** 1280×720, Fullscreen ON, Scale to fit  
**Tags:** japanese, ryokan, tea, matcha, onsen, cozy, relaxing, lo-fi, healing, godot, browser

**SEO:** 作業用BGM 和風, ローファイ 日本, 癒しゲーム 無料, 茶道 ゲーム, 庭園 ゲーム, 桜 ゲーム

(Full JA description body → see Agent 3 section in orchestrator response)

---

## 8. Music Plan — 24 Tracks

**Files:** `themes/japanese_ryokan/audio/healing_track_{01..24}.ogg`  
**Albums:** Vol.1 Morning Garden (01–12) / Vol.2 Evening Onsen (13–24)  
**Source:** Soundraw (wa-lofi/koto/ambient) or healing_auto Suno pipeline  
**Naming in UI:** Serenity 1–24

---

## 9. Sakura Rain Shader (Agent 2)

Adapt `cafe_background.gd` RAIN_SHADER:
- 3 shoji window UV rects (`win1`–`win3`) — NOT luminance mask
- Texture: `sakura_petals_tile.png` (seamless, dark/transparent bg)
- `tools/diag_sakura.gd` for UV calibration when `ryokan_bg.png` changes
- CPUParticles2D rain **off** (same lesson as CozyNeon rain fix)

---

## 10. Parity Checklist vs CozyNeonRainCafe

| Feature | Required |
|---------|----------|
| 60-node tech tree | ✅ matcha/garden/onsen/season/omotenashi |
| 53 decor .tres + png | ✅ |
| 24 .ogg + 2 albums | ✅ |
| i18n 182+ keys × EN/KO/JA | ✅ (JA default) |
| Music visualizer (spectrum) | ✅ sakura HSV palette |
| Window particle shader (UV mask) | ✅ sakura on shoji only |
| Decor economy (no refund exploit) | ✅ |
| Snapshot share | ✅ `my_serenity_ryokan.png` |
| NEW badge on decor | ✅ |
| F11 fullscreen | ✅ |
| Headless tests 7+ | ✅ + test_theme_manager + test_save_migration_v4 |
| Web export + package_itch.ps1 | ✅ |
| CONTINUE.md handoff quality | ✅ |
| Ko-fi button | ✅ lofiharu |
| YT integration | ✅ **exceeds** (4-link popup + 8h export) |
| Premium DLC | ✅ **exceeds** (5 packs vs 2) |

---

## Open Questions (STEP 1 → 사용자 확인)

1. **일본 힐링 YT 채널 핸들** — `@SerenityHealingJP` placeholder. 실제 URL 알려주시면 `theme.tres`에 고정.
2. **Default theme on first launch** — `japanese_ryokan` vs `cyberpunk`?
3. **8h vs 10h export** — CozyNeon은 10h가 수십GB라 8h 추천. 동일?

---

*STEP 2 시작 명령: "SerenityRyokanGarden STEP 2 — ThemeManager scaffold 구현해줘"*
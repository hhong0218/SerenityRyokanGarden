# SerenityRyokanGarden — CONTINUE

## 집에서 시작할 때
```
SerenityRyokanGarden STEP 작업 이어서 하자. CONTINUE.md 읽고 현재 상태 파악해줘.
```

## 핸드오프 (2026-06-18 — STEP 3–4 완료)

**브랜치:** `feat/japanese-ryokan-theme` (로컬 scaffold, 미푸시)

**완료 (STEP 3):**
- `ryokan_bg.png` + `sakura_petals_tile.png` procedural placeholder
- 5 decor MVP PNG (chabudai, stone_lantern, kyusu_set, shoji_panel, koi_pond_edge) + starter 7종
- `tools/gen_ryokan_assets.py` / `tools/gen_ryokan_decor_tres.py`
- 108 `.tres` (53 free + 55 premium) in `themes/japanese_ryokan/resources/decor/`

**완료 (STEP 4):**
- Ryokan tech tree **60 nodes** (`themes/japanese_ryokan/data/tech_tree_data.gd`)
- Theme-aware: `order_manager` MENU, `decor_catalog` PREMIUM_PACKS, `decor_manager` sprite path
- Ryokan brewing: 11 base menus + 14 DLC menus in `recipe_book.gd`
- **5 Premium DLC skeleton** (sakura_spring / momiji_autumn / onsen_twilight / tea_ceremony / snow_garden)
- Redeem PACK4: SAKU / MOMI / ONSN / CERE / SNOW
- Headless: `test_theme_manager` PASS, `verify_ryokan_content` PASS, `verify_packs` PASS (ryokan)

**규모:**
| | cyberpunk | japanese_ryokan |
|--|-----------|-----------------|
| 테크트리 | 60+ | **60** |
| 데코 .tres | 80+ | **108** (53 free) |
| 프리미엄 팩 | 3 | **5** |
| 트랙 .ogg | 24 | 0 (경로만) |

**완료 (STEP 7-2):**
- `sakura_uv.gd` — shoji win1~3 UV 스캔 정렬 + PureFlow 튜닝
- `diag_sakura.gd` + `test_sakura_uv.gd` — UV 스캔/검증
- `docs/STEP7_2_SAKURA_F5.md` — visual checklist + F5 가이드

**다음 (STEP 7-3+):**
1. **F5 사용자 확인** — `docs/STEP7_2_SAKURA_F5.md` 체크리스트 A~J
2. AI decor PNG 교체 (`docs/DECOR_PROMPTS_STEP2.md` → Higgsfield/Grok Imagine)
3. `healing_track_01..24.ogg` 삽입 (경로: `themes/japanese_ryokan/audio/`)
4. itch web export 검증 (`export/package_itch.ps1`)
5. cyberpunk `verify_packs` 별도 실행 (테마 전환 후)
6. `gen_codes.py` ryokan 팩 코드 발급

**YT:** @PureFlowAesthetic (ryokan) / @NeonRainRefuge (cyberpunk)  
**8h video ID:** `project.godot` → `serenity/youtube/ryokan_8h_video_id`

**환경:** Godot 4.6.3, ffmpeg=`C:\ffmpeg\bin\ffmpeg.exe`

**헤드리스 테스트:**
```powershell
$g = "C:\Users\hhong\Downloads\godot46_extracted\Godot_v4.6.3-stable_win64_console.exe"
cd C:\Users\hhong\projects\SerenityRyokanGarden
& $g --headless -s res://tools/test_theme_manager.gd
& $g --headless -s res://tools/verify_ryokan_content.gd
& $g --headless -s res://tools/verify_packs.gd
```
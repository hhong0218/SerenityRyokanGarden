# SerenityRyokanGarden — HANDOFF / CONTINUE

> **마지막 업데이트:** 2026-06-18  
> **GitHub:** https://github.com/hhong0218/SerenityRyokanGarden  
> **기본 브랜치:** `master` · **개발 브랜치:** `feat/japanese-ryokan-theme`  
> **upstream:** `CozyNeonRainCafe` (cyberpunk 원본 유지)

---

## 집/다음 세션에서 이렇게 시작

```
SerenityRyokanGarden 이어서 하자. CONTINUE.md 읽고 현재 상태 파악해줘.
```

```powershell
cd C:\Users\hhong\projects\SerenityRyokanGarden
git pull origin master
git checkout feat/japanese-ryokan-theme   # 기능 작업 시
```

---

## 프로젝트 Goal (절대 우선)

**SerenityRyokanGarden** = 일본풍 료칸 + 정원 + 말차 카페 (Godot 4.6)  
**CozyNeonRainCafe** 수준 이상: skeleton, manager, decor, brewing, UI, YT, theme switch, DLC, web export

| 고정 채널 | 테마 |
|-----------|------|
| @PureFlowAesthetic | `japanese_ryokan` (기본) |
| @NeonRainRefuge | `cyberpunk` (기존 유지) |

**게임 제작만** — OGG/10h mix **파일 생성** 제외 (8h export **파이프라인 코드**는 포함)

---

## 완료된 작업 (STEP 1 → 7-2)

### STEP 1 — Blueprint ✅
- `docs/BLUEPRINT_STEP1.md` — 아키텍처, 5 DLC, itch JA 카피, Git 전략

### STEP 2 — ThemeManager Scaffold ✅
- `scripts/theme_manager.gd` autoload (첫 번째 로드)
- Save **v4** — `user://serenity_save.json`, 테마별 진행도 분리
- `ThemeBackground` facade, cyberpunk `CafeBackground` 그대로 유지
- YT 4-link popup (Channel / 8h / Live / Subscribe)
- `tools/youtube_export.gd` 8h 파이프라인 스캐폴드

### STEP 3 — Ryokan BG + Decor MVP ✅
- `ryokan_bg.png`, `sakura_petals_tile.png` (procedural placeholder)
- decor MVP PNG 9종 (`themes/japanese_ryokan/sprites/decor/`)
- `tools/gen_ryokan_assets.py`, `tools/gen_ryokan_decor_tres.py`

### STEP 4 — Full Ryokan Content ✅
- 테크트리 **60 nodes** — `themes/japanese_ryokan/data/tech_tree_data.gd`
- 데코 **108 .tres** (53 free + 55 premium) — `themes/japanese_ryokan/resources/decor/`
- 테마 인식: `order_manager`, `decor_catalog`, `decor_manager`, `payment_panel`
- 브루잉: ryokan 메뉴 11 + DLC 14 — `recipe_book.gd`, `locale.gd`
- **5 Premium DLC skeleton** + redeem PACK4 (SAKU/MOMI/ONSN/CERE/SNOW)

### STEP 5 — Premium DLC Wiring ✅ (skeleton)
- `ThemeManager.get_premium_packs()` — 테마별 팩 분리
- `SaveManager.redeem_pack_code()` — 팩 메뉴 일괄 해금
- cyberpunk 3팩 / ryokan 5팩

### STEP 6 — Headless Tests ✅ (11종)
| 테스트 | 상태 |
|--------|------|
| `test_theme_manager` | PASS |
| `verify_ryokan_content` | PASS |
| `verify_packs` (ryokan) | PASS |
| `test_locale` | PASS |
| `test_decor_economy` | PASS |
| `test_tech_tree_unlock` | PASS |
| `test_ryokan_unlock` | PASS |
| `test_tech_tree_ui` | PASS (60 cards) |
| `test_snapshot` | PASS |
| `test_visualizer_layout` | PASS |
| `test_sakura_uv` | PASS |

### STEP 7-1 — GitHub ✅
- Repo: https://github.com/hhong0218/SerenityRyokanGarden
- `master` + `feat/japanese-ryokan-theme` 푸시 완료
- 커밋: `911c697` feat: dual-theme scaffold (STEP 1-7)

### STEP 7-2 — Sakura Shader UV + PureFlow 튜닝 ✅
- `themes/japanese_ryokan/data/sakura_uv.gd` — shoji win1~3 UV + 셰이더 파라미터
- `themes/japanese_ryokan/scripts/ryokan_background.gd` — day/night strength, particles
- `tools/diag_sakura.gd` — BG 스캔 + `--validate`
- `tools/test_sakura_uv.gd` — 헤드리스 UV 정렬
- `docs/STEP7_2_SAKURA_F5.md` — **F5 visual checklist A~J**

---

## 현재 규모 vs 목표

| 항목 | cyberpunk | japanese_ryokan | 목표 |
|------|-----------|-----------------|------|
| 테크트리 노드 | 60+ | **60** ✅ | 60 |
| 데코 .tres | 80+ | **108** (53 free) ✅ | 53+ free |
| 프리미엄 DLC | 3팩 | **5팩** ✅ | 5팩 |
| 오디오 .ogg | 24 | **0** (경로만) | 24 |
| i18n 키 | 182+ | **327+** (부분 overlay) | full parity |
| 헤드리스 테스트 | 7+ | **11** ✅ | 9+ |
| F5 visual | 검증됨(cyber) | **미확인** ⏳ | PASS |
| Web export itch | skeleton | **미검증** ⏳ | ready |
| AI decor PNG | 80+ | **9 placeholder** | 53+ |

---

## 핵심 파일 맵 (다음 작업 시 참고)

```
scripts/
  theme_manager.gd      ← 테마 registry, MENU, premium packs, YT URLs
  save_manager.gd       ← v4 per-theme save, redeem, own_pack
  theme_background.gd   ← 배경 scene swap
  main.gd               ← ThemeBtn, snapshot, headless fallback

themes/japanese_ryokan/
  data/sakura_uv.gd     ← 쇼지 UV + PureFlow 셰이더 튜닝 ★
  data/tech_tree_data.gd
  data/decor_index.gd
  scripts/ryokan_background.gd
  sprites/ryokan_bg.png, sakura_petals_tile.png, decor/*.png
  resources/decor/*.tres
  audio/                ← healing_track_01..24.ogg 넣을 곳 (비어있음)

tools/
  diag_sakura.gd        ← ryokan_bg UV 재캘리브레이션
  gen_ryokan_assets.py  ← placeholder PNG 생성
  gen_ryokan_decor_tres.py
  youtube_export.gd     ← 8h mix export
  test_*.gd             ← 헤드리스 테스트 11종

docs/
  BLUEPRINT_STEP1.md
  DECOR_PROMPTS_STEP2.md  ← AI decor 프롬프트 5종
  STEP7_2_SAKURA_F5.md    ← F5 체크리스트 ★
  ITCH_LAUNCH.md
  PREMIUM_DELIVERY.md
```

---

## 다음 작업 (우선순위 순)

### 🔴 STEP 7-3 — F5 사용자 검증 (15분)
**담당:** 사용자 직접  
**가이드:** `docs/STEP7_2_SAKURA_F5.md` 체크리스트 A~J

1. Godot 4.6.3 → F5
2. 사쿠라가 **쇼지 3칸 안에만** 보이는지
3. 🏯 Theme 버튼 → cyberpunk 전환 → 비 내리는지 → ryokan 복귀
4. ▶ PureFlow.Aesthetic YT popup 4버튼 동작
5. 📸 스냅샷 → `user://my_serenity_ryokan.png`

**UV 어긋나면:**
```powershell
$g = "...\Godot_v4.6.3-stable_win64_console.exe"
& $g --headless -s res://tools/diag_sakura.gd
# → sakura_uv.gd SHOJI_WINS 업데이트
```

---

### 🟠 STEP 8 — AI Decor + Background 교체
**프롬프트:** `docs/DECOR_PROMPTS_STEP2.md`  
**파이프라인:**
```
Grok Imagine / Higgsfield 생성
  → remove_background
  → themes/japanese_ryokan/sprites/decor/<id>.png
  → godot --import
  → diag_sakura.gd (배경 교체 시 UV 재스캔)
```

**우선 5종 MVP:** chabudai, stone_lantern, kyusu_set, shoji_panel, koi_pond_edge  
**배경:** `ryokan_bg.png` AI 교체 → **반드시** `diag_sakura.gd` 재실행

---

### 🟠 STEP 9 — Ryokan Audio 경로 (파일 삽입만)
- 폴더: `themes/japanese_ryokan/audio/`
- 파일명: `healing_track_01.ogg` ~ `healing_track_24.ogg`
- **생성 안 함** — 사용자/외부에서 파일만 드롭
- 삽입 후 F5 → music_player 앨범 재생 확인

---

### 🟡 STEP 10 — Web Export + itch
```powershell
cd C:\Users\hhong\projects\SerenityRyokanGarden
.\export\package_itch.ps1
```
- `export_presets.cfg` Web preset 확인
- `docs/ITCH_LAUNCH.md` 메타데이터
- slug: `serenity-ryokan-garden`

---

### 🟡 STEP 11 — Premium DLC 운영
```powershell
py -3 tools/gen_codes.py   # ryokan 5팩 코드 발급 (PACK4: SAKU/MOMI/ONSN/CERE/SNOW)
```
- `assets/redeem_whitelist.txt` 업데이트
- `docs/PREMIUM_DELIVERY.md` 참조
- Ko-fi 상품 연동

---

### 🟢 STEP 12 — 8h Export (파이프라인만)
```powershell
# ryokan 24트랙 삽입 후:
& $g --headless -s res://tools/youtube_export.gd
```
- `project.godot` → `serenity/youtube/ryokan_8h_video_id` 업로드 후 설정
- ffmpeg: `C:\ffmpeg\bin\ffmpeg.exe`

---

## 환경 (고정)

| 도구 | 경로 |
|------|------|
| Godot 4.6.3 | `C:\Users\hhong\Downloads\godot46_extracted\Godot_v4.6.3-stable_win64_console.exe` |
| ffmpeg | `C:\ffmpeg\bin\ffmpeg.exe` |
| 로컬 프로젝트 | `C:\Users\hhong\projects\SerenityRyokanGarden` |
| GitHub | https://github.com/hhong0218/SerenityRyokanGarden |

---

## 헤드리스 전체 테스트 (한 번에)

```powershell
$g = "C:\Users\hhong\Downloads\godot46_extracted\Godot_v4.6.3-stable_win64_console.exe"
cd C:\Users\hhong\projects\SerenityRyokanGarden

$tests = @(
  "test_theme_manager", "verify_ryokan_content", "verify_packs",
  "test_locale", "test_decor_economy", "test_tech_tree_unlock",
  "test_ryokan_unlock", "test_tech_tree_ui", "test_snapshot",
  "test_visualizer_layout", "test_sakura_uv"
)
foreach ($t in $tests) {
  Write-Host "=== $t ===" -ForegroundColor Cyan
  & $g --headless -s "res://tools/$t.gd"
}
```

**cyberpunk verify_packs** (별도 — 테마 전환 필요):
- `verify_packs.gd`는 **현재 활성 테마** 팩만 검사
- cyberpunk 3팩 검증은 F5에서 cyberpunk 전환 후 또는 테스트에 ThemeManager cyberpunk 설정 추가

---

## Git 워크플로

```powershell
# 기능 작업
git checkout feat/japanese-ryokan-theme
git pull origin master
# ... 작업 ...
git add -A && git commit -m "feat: ..."
git push origin feat/japanese-ryokan-theme

# master 병합 (F5 + headless green 후)
git checkout master
git merge feat/japanese-ryokan-theme
git push origin master
```

**병합 정책:** F5 3종 검증 + headless 11 tests green + **사용자 승인**

---

## 알려진 이슈 / 주의

1. **Placeholder 아트** — ryokan_bg/decor는 procedural PNG. AI 교체 전까지 F5 비주얼은 rough.
2. **Ryokan audio 0/24** — 경로만 정의, 재생 시 MUSIC_NO_TRACK 또는 cyberpunk 트랙 폴백 가능.
3. **Premium decor locale** — free 53종 DECOR 키 완료, premium 55종은 JA scaffold (en/ko 보강 필요 시 `gen_ryokan_locale_decor.py` 재실행).
4. **8h video ID** — `PLACEHOLDER_RYOKAN_8H` → 업로드 후 `project.godot` 수정.
5. **redeem_codes** — ryokan 5팩 코드는 `gen_codes.py` 확장 후 whitelist 갱신 필요.

---

## 7-Step Loop 로드맵 (잔여)

| Step | 내용 | 상태 |
|------|------|------|
| 1 Blueprint | | ✅ |
| 2 ThemeManager | | ✅ |
| 3 Ryokan BG + 5 decor MVP | placeholder | ✅ |
| 4 60 nodes / 53 decor / brewing | | ✅ |
| 5 Premium DLC 5-pack skeleton | | ✅ |
| 6 YT polish + achievements + snapshot JA | 부분 | 🔄 |
| 7 Web export + itch + F5 all green | | ⏳ **다음** |

---

## YT / 8h 설정 위치

```
project.godot:
  serenity/youtube/ryokan_8h_video_id = "PLACEHOLDER_RYOKAN_8H"
  serenity/youtube/cyberpunk_8h_video_id = "PLACEHOLDER_CYBERPUNK_8H"

scripts/theme_manager.gd:
  YT_PUREFLOW_CHANNEL = @PureFlowAesthetic
  YT_NEON_CHANNEL     = @NeonRainRefuge
```

---

*이 파일을 업데이트할 때: 완료 STEP 체크 + "다음 작업" 우선순위 갱신 + GitHub 커밋 해시 기록*
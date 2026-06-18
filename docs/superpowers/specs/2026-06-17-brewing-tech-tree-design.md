# 52노드 브루잉 테크트리 — 설계 문서

작성일: 2026-06-17
프로젝트: Cozy Neon Rain Cafe (Godot 4.6 / GDScript / GL Compatibility)

## 1. 목표

플레이어가 **게임 골드(매출)**를 써서 직접 해금 노드를 찍는 **분기형 52노드 테크트리**를 추가한다.
기존의 "레벨이 오르면 메뉴가 자동 해금"되는 수동적 진행을, 플레이어 선택형 트리로 대체해 진행감(progression)과 리텐션을 높인다.

## 2. 확정 결정사항 (사용자)

1. **해금 화폐 = 게임 내 골드** (`SaveManager.get_coins()` = 누적매출 − 사용액). 추가 화폐 없음.
2. **트리 구조 = 분기형** (4개 테마 분기, 각 노드는 선행 노드 요구).
3. **노드 효과 = 메뉴 해금 + 오브제(데코) 해금 + 노래(트랙) 해금**. 패시브 수치 보너스는 없음.
4. **노드 수 = 52개 전부**.

## 3. 콘텐츠 매핑 (전부 실재 ID, 신규 에셋 불필요)

총 **52노드 = 메뉴 12 + 데코 30 + 트랙 10**.

- **메뉴 12종** (`RecipeBook.RECIPES`): americano, latte, tea, mocha, matcha, cocoa, cake, coldbrew, special_blend, galaxy_latte, neon_float, signature
- **데코 30종**: 전체 35개 `.tres` 중 **진짜 프리미엄(유료 전용) 5개 제외** — `wp_cyberpunk`, `fl_neongrid`, `neon_lofiharu`, `turntable_gold`, `bird_neon` (`is_premium=true`). 나머지 30개는 트리 노드가 `own_decor()`로 무료 해금.
- **트랙 10개**: `track_01`~`track_10` ("Neon Rain 1~10"). `SaveManager.unlock_track()`/`is_track_unlocked()` 메커니즘은 이미 존재하나 현재 `music_player`가 미사용 → 본 작업에서 연결. 오디오 파일이 아직 없으면 기존 "곧 공개" 처리 유지(우아한 폴백).

### 4분기 × 13노드 배치

| 분기 | 노드(13) |
|---|---|
| **☕ 에스프레소 로드** | 메뉴5: americano(루트)→latte→coldbrew→mocha→special_blend · 가구6: cnt_classic, stool_bar, tbl_round, chair_soft, booth_neon, sofa_corner · 네온2: neon_open, neon_coffee |
| **🍵 티 & 디저트** | 메뉴4: tea(루트)→matcha→cocoa→cake · 식물7: plant_monstera, plant_succulent, plant_cactus, plant_flower, plant_hanging, plant_palm, plant_bonsai · 소품2: books_stack, candle_set |
| **🌈 네온 시그니처** | 메뉴3: galaxy_latte, neon_float, signature · 네온2: neon_heart, neon_rain · 벽지3: wp_neon_pink, wp_woodtone, wp_midnight · 바닥2: fl_checker, fl_warmwood · 기타3: cat_window, dog_sleepy, rug_cozy |
| **🎵 무드 스테이지** | 트랙10: track_01~track_10 · 오디오2: lp_shelf, speaker_pair · 포스터1: poster_album |

검산: 메뉴 5+4+3=12, 데코 8+9+10+3=30, 트랙 10. 합 52. ✓

## 4. 아키텍처 (기존 패턴 준수)

기존 코드베이스는 autoload 싱글톤 + `SaveManager.data` dict + (`.tscn`+`.gd`) 패널 UI 패턴이 일관적이다. 그대로 따른다.

### 4.1 신규 autoload `TechTree` (`scripts/tech_tree.gd`)
`RecipeBook`/`DecorCatalog`와 동일 위상. 트리 데이터와 순수 조회 로직만 보유(세이브 상태는 SaveManager가 소유).

```
const BRANCHES := { "espresso": {...}, "tea": {...}, "neon": {...}, "mood": {...} }
const NODES := {
  "<node_id>": {
    "name": String, "branch": String, "tier": int, "cost": int,
    "unlock_type": "menu"|"decor"|"track", "unlock_id": String,
    "requires": Array[String],   # 선행 노드 id
  }, ...
}
func nodes_in_branch(branch) -> Array
func node(id) -> Dictionary
func prereqs_met(id) -> bool         # requires 전부 unlocked인지 (SaveManager 조회)
func can_unlock(id) -> bool          # prereqs_met && !이미해금 && 골드충분
```

### 4.2 `SaveManager` 확장
- `data["unlocked_nodes"] = []` 추가 + `_migrate()`에 보강 + `SAVE_VERSION` → 3.
- `unlock_tech_node(node_id) -> bool`: `can_unlock` 확인 → `spend_coins(cost)` → `unlocked_nodes`에 추가 → `unlock_type`에 따라 `unlock_menu`/`own_decor`/`unlock_track` 호출 → `tech_changed.emit()`.
- `is_node_unlocked(node_id) -> bool`.
- 신규 signal `tech_changed`.
- **루트/스타터 노드 자동 해금**: `_ensure_starter_ownership` 시 cost=0인 루트 노드(americano/tea 등 + 기존 시작 데코)를 `unlocked_nodes`에 자동 등록.

### 4.3 기존 레벨 자동해금 대체
- `_recalc_level()`에서 `_unlock_menu_for_level(new_level)` 호출 제거. `_unlock_menu_for_level` 함수는 보존하되 미호출(또는 삭제) — 메뉴 해금 단일 경로 = 테크트리.
- `RecipeBook.is_unlocked(ing)`(재료 level_req 게이트)는 그대로 둔다. 단, 메뉴 노드 해금 시 해당 레시피에 필요한 재료가 잠겨 있으면 안 되므로, **노드 cost/tier를 해당 재료 level_req보다 충분히 뒤(또는 노드 해금이 재료도 같이 보장)되도록** 배치. 구현 단계에서 노드별 검증.
  - 보강안: 메뉴 노드 해금 시 그 레시피가 쓰는 재료들도 함께 보장하는 것이 안전 → `unlock_menu` 확장 또는 노드에 보조 재료 해금 포함(구현 계획에서 확정).

### 4.4 신규 UI `TechTreeUI` (`scenes/TechTreeUI.tscn` + `scripts/tech_tree_ui.gd`)
- 좌측바(`LeftBar`)에 `🔬 테크트리` 버튼 추가. `main.gd`의 상호배타 모달 로직에 편입(`_open_techtree`가 decor/collection/brew 닫기).
- **분기형 비주얼 노드그래프**: 4개 분기를 열(column)로, 각 노드를 버튼 카드로 배치하고 선행→후행 노드를 연결선(Line2D 또는 그려진 선)으로 잇는다. 가로 스크롤.
- 노드 상태 3종: **해금됨**(✅, 밝게), **해금가능**(prereqs_met + 골드충분, 강조 테두리), **잠금**(🔒, 흐리게). 노드 클릭 → 비용 차감 후 해금 + FloatingText 연출.
- 상단에 현재 골드 표시. `tech_changed`/`coins_changed`로 갱신.

### 4.5 비용 스케일 (tier 기반, 골드)
| tier | 비용(골드) |
|---|---|
| 0 (루트/스타터) | 0 (자동 해금) |
| 1 | 30 |
| 2 | 70 |
| 3 | 130 |
| 4 | 220 |
| 5 | 350 |
| 6+ | 500~600 |

골드 = 누적매출 − 사용액. 기존 데코 가격대(25~200)와 정합. 깊은 시그니처/트랙 노드가 후반 목표가 되도록.

## 5. 데이터 흐름

```
플레이어 노드 클릭
  → TechTreeUI._on_node_pressed(id)
  → SaveManager.unlock_tech_node(id)
      → TechTree.can_unlock(id) 검사
      → spend_coins(cost)
      → unlocked_nodes += id
      → switch(unlock_type): unlock_menu / own_decor / unlock_track
      → tech_changed.emit(); coins_changed.emit()
  → TechTreeUI._refresh() (시그널 수신) + FloatingText 연출
```

메뉴 해금분은 주문 생성(`order_manager`)에서 `is_menu_unlocked`로 이미 게이트됨 → 자동 반영.
데코 해금분은 `decor_ui`에서 `owns_decor`로 즉시 사용 가능.
트랙 해금분은 `music_player`가 `is_track_unlocked`로 재생목록 필터(연결 작업 포함).

## 6. 테스트 / 검증

- **헤드리스 데이터 검증**: 52노드 ID 유일성, 모든 `unlock_id`가 실재(RECIPES/decor items/track 슬롯에 존재), 모든 `requires`가 유효 노드 id, 분기당 13개·합계 52, 비용 ≥ 0. → Godot `--headless --script` 또는 `tools/`의 기존 검증 스크립트 패턴 활용.
- **세이브 마이그레이션**: 구버전 세이브(v2) 로드 시 `unlocked_nodes` 보강·루트 자동해금 동작.
- **수동/플레이 검증**: F5 실행 → 테크트리 패널 열림, 골드로 노드 해금, 메뉴/데코/트랙 실제 반영, 모달 상호배타.

## 7. 비범위 (YAGNI)

- 패시브 수치 보너스 노드 없음(결정사항 3).
- 노드 환불/리스펙 없음.
- 트리 자동 추천/검색 없음.
- 유료 프리미엄 데코 5종은 트리에서 제외(결제 경로 유지).
- 신규 아트/오디오 에셋 제작 없음(track 파일은 추후 별도).

## 8. 파일 변경 요약

- 신규: `scripts/tech_tree.gd` (autoload), `scenes/TechTreeUI.tscn`, `scripts/tech_tree_ui.gd`
- 수정: `scripts/save_manager.gd` (unlocked_nodes + unlock API + 마이그레이션 + 레벨 자동해금 제거), `scripts/main.gd` (버튼/모달 배선), `scenes/Main.tscn` (LeftBar 버튼 + TechTreeUI 노드), `project.godot` (autoload 등록), `scripts/music_player.gd` (트랙 해금 필터 연결)
- 검증: `tools/` 헤드리스 검증 스크립트

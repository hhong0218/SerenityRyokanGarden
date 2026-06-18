extends Node

## Autoload: economy, decor, progression, settings.

const SAVE_PATH := "user://serenity_save.json"
const LEGACY_SAVE_PATH := "user://cafe_save.json"
const SAVE_VERSION := 4

const PER_THEME_KEYS: Array[String] = [
	"playlist_index", "album_index", "total_served", "total_earnings", "coins_spent",
	"cafe_level", "owned_decor", "seen_decor", "seen_decor_init", "placed_decor",
	"flipped_decor", "active_wallpaper", "active_floor", "unlocked_menu",
	"unlocked_nodes", "unlocked_ingredients", "unlocked_tracks", "reward_unlocked_decor",
	"redeemed_codes", "first_regular_done", "ambient_mode",
]

const LEVEL_THRESHOLDS: Array[int] = [0, 50, 150, 300, 500, 800, 1200, 1800, 2600, 3600]

signal coins_changed(new_total: int)
signal level_changed(new_level: int)
signal decor_changed
signal tech_changed
signal seen_changed

var data := {
	"save_version": SAVE_VERSION,
	"active_theme": "japanese_ryokan",
	"themes": {},
	"locale": "ja",
	"playlist_index": 0,
	"volume_db": -6.0,
	"total_served": 0,
	"total_earnings": 0,
	"coins_spent": 0,
	"cafe_level": 1,
	"owned_decor": [],
	"seen_decor": [],
	"seen_decor_init": false,
	"placed_decor": {},
	"flipped_decor": {},
	"active_wallpaper": "wp_neon_pink",
	"active_floor": "fl_checker",
	"unlocked_menu": ["latte", "americano", "tea"],
	"unlocked_nodes": [],
	"unlocked_ingredients": [],
	"unlocked_tracks": [],
	"ambient_mode": false,
	"ads_enabled": true,
	"yt_clicks": 0,
	"achievements": [],
	"reward_unlocked_decor": [],
	"redeemed_codes": [],
	"first_regular_done": false,
	"invited": false,
}

## 초대 바이럴 — 친구 초대 시 한정 아이템 1개 + 코인 보상(최초 1회)
## ⚠ 반드시 비프리미엄 아이템이어야 함(프리미엄 팩 아이템이면 무료 누수)
var INVITE_REWARD_DECOR: String:
	get: return ThemeManager.get_invite_reward_decor()
const INVITE_REWARD_COINS := 50


func _ready() -> void:
	load_game()
	_import_legacy_save_if_needed()
	_migrate()
	ThemeManager.theme_changing.connect(flush_theme_progress)
	ThemeManager.apply_saved_theme()
	hydrate_theme_progress(ThemeManager.get_active_id())
	_ensure_starter_ownership()
	_ensure_premium_build()


func save_game() -> bool:
	# 원자적 기록: tmp 에 먼저 쓰고 → 성공 시 기존본을 .bak 백업 → tmp 를 본파일로 교체.
	# 기록 중 크래시/전원차단에도 본파일이 잘리지 않아 결제 자산(owned/redeemed) 보존.
	data["save_version"] = SAVE_VERSION
	var tmp_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("세이브 실패(tmp 열기): %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	var dir := DirAccess.open("user://")
	if dir == null:
		push_error("세이브 실패(user:// 접근)")
		return false
	if dir.file_exists(SAVE_PATH):
		dir.copy(SAVE_PATH, SAVE_PATH + ".bak")
	var err := dir.rename(tmp_path, SAVE_PATH)
	if err != OK:
		push_error("세이브 실패(rename): %d" % err)
		return false
	return true


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		# 본파일이 없고 백업만 있으면(직전 저장 중 사고) 백업에서 복구
		if FileAccess.file_exists(SAVE_PATH + ".bak"):
			_load_from(SAVE_PATH + ".bak")
		return
	if not _load_from(SAVE_PATH):
		# 본파일 파싱 실패 → 백업으로 폴백(전체 리셋 방지)
		_load_from(SAVE_PATH + ".bak")


func _load_from(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		for key in parsed:
			data[key] = parsed[key]
		return true
	return false


func _import_legacy_save_if_needed() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		return
	if FileAccess.file_exists(LEGACY_SAVE_PATH):
		_load_from(LEGACY_SAVE_PATH)


func flush_theme_progress(theme_id: String, _new_id: String = "") -> void:
	if theme_id == "":
		return
	if not data.has("themes"):
		data["themes"] = {}
	data["themes"][theme_id] = _extract_theme_blob()


func hydrate_theme_progress(theme_id: String) -> void:
	if not data.has("themes"):
		data["themes"] = {}
	var blob: Dictionary = data["themes"].get(theme_id, ThemeManager.default_theme_blob(theme_id))
	if blob.is_empty():
		blob = ThemeManager.default_theme_blob(theme_id)
	_apply_theme_blob(blob)
	data["active_theme"] = theme_id


func _extract_theme_blob() -> Dictionary:
	var blob := {}
	for key in PER_THEME_KEYS:
		if data.has(key):
			blob[key] = data[key]
	return blob


func _apply_theme_blob(blob: Dictionary) -> void:
	for key in PER_THEME_KEYS:
		if blob.has(key):
			data[key] = blob[key]
		elif key in ["owned_decor", "seen_decor", "unlocked_menu", "unlocked_nodes",
				"unlocked_ingredients", "unlocked_tracks", "reward_unlocked_decor", "redeemed_codes"]:
			data[key] = []
		elif key in ["placed_decor", "flipped_decor"]:
			data[key] = {}
		elif key == "seen_decor_init":
			data[key] = false
		elif key == "first_regular_done":
			data[key] = false
		elif key == "ambient_mode":
			data[key] = false
		elif key == "playlist_index" or key == "album_index":
			data[key] = 0
		elif key == "cafe_level":
			data[key] = 1
		elif key in ["total_served", "total_earnings", "coins_spent"]:
			data[key] = 0
		elif key == "active_wallpaper":
			data[key] = ThemeManager.get_default_wallpaper()
		elif key == "active_floor":
			data[key] = ThemeManager.get_default_floor()


func _migrate() -> void:
	var ver := int(data.get("save_version", 1))
	if ver < 4:
		_migrate_to_v4()
	if not data.has("save_version"):
		data["save_version"] = 1
	# 배열 필드: 키 부재뿐 아니라 손상(null/비배열)도 정규화 — 타입힌트 Array 대입 크래시 방지
	for key in ["owned_decor", "unlocked_menu", "unlocked_tracks", "achievements", "reward_unlocked_decor", "redeemed_codes", "unlocked_nodes", "unlocked_ingredients", "seen_decor"]:
		if not (data.get(key) is Array):
			data[key] = []
	# 딕셔너리 필드도 동일 정규화
	for key in ["placed_decor", "flipped_decor"]:
		if not (data.get(key) is Dictionary):
			data[key] = {}
	if not data.has("active_wallpaper"):
		data["active_wallpaper"] = "wp_neon_pink"
	if not data.has("active_floor"):
		data["active_floor"] = "fl_checker"
	if not data.has("coins_spent"):
		data["coins_spent"] = 0
	if not data.has("cafe_level"):
		data["cafe_level"] = 1
	if not data.has("ads_enabled"):
		data["ads_enabled"] = true
	if not data.has("yt_clicks"):
		data["yt_clicks"] = 0
	if not data.has("invited"):
		data["invited"] = false
	if not data.has("locale"):
		data["locale"] = "en"
	_recalc_level()


func _migrate_to_v4() -> void:
	var flat := data.duplicate(true)
	var cyber_blob := {}
	for key in PER_THEME_KEYS:
		if flat.has(key):
			cyber_blob[key] = flat[key]
	if not cyber_blob.has("active_wallpaper"):
		cyber_blob["active_wallpaper"] = "wp_neon_pink"
	if not cyber_blob.has("active_floor"):
		cyber_blob["active_floor"] = "fl_checker"
	data.clear()
	data["save_version"] = 4
	data["active_theme"] = flat.get("active_theme", ThemeManager.THEME_JAPANESE_RYOKAN)
	data["locale"] = flat.get("locale", "ja")
	data["volume_db"] = flat.get("volume_db", -6.0)
	data["yt_clicks"] = flat.get("yt_clicks", 0)
	data["invited"] = flat.get("invited", false)
	data["achievements"] = flat.get("achievements", [])
	data["ads_enabled"] = flat.get("ads_enabled", true)
	data["themes"] = {
		ThemeManager.THEME_CYBERPUNK: cyber_blob,
		ThemeManager.THEME_JAPANESE_RYOKAN: ThemeManager.default_theme_blob(ThemeManager.THEME_JAPANESE_RYOKAN),
	}
	for key in PER_THEME_KEYS:
		data.erase(key)


func _ensure_starter_ownership() -> void:
	for starter_id in ThemeManager.get_starter_decor_ids():
		own_decor(starter_id, false)
	for menu_id in ThemeManager.get_starter_menu_ids():
		unlock_menu(menu_id)
	_ensure_root_nodes()
	# 최초 1회: 시작 시점에 소유한 데코는 모두 '본 것'으로 시드 (스타터가 new로 안 뜨게)
	if not bool(data.get("seen_decor_init", false)):
		data["seen_decor"] = data["owned_decor"].duplicate()
		data["seen_decor_init"] = true
	save_game()


# ── 꾸미기 'NEW' 뱃지: 해금됐으나 아직 패널에서 안 본 데코 ──

func is_decor_new(item_id: String) -> bool:
	return owns_decor(item_id) and item_id not in data.get("seen_decor", [])


func mark_decor_seen(item_id: String) -> void:
	var seen: Array = data["seen_decor"]
	if item_id not in seen:
		seen.append(item_id)
		data["seen_decor"] = seen
		save_game()
		seen_changed.emit()


## 전체 신규(해금됐으나 미열람) 데코 수 — 좌측 꾸미기 버튼 뱃지용
func new_decor_count() -> int:
	var n := 0
	for id in DecorCatalog.items:
		if is_decor_new(str(id)):
			n += 1
	return n


## 비용 0 테크노드(스타터 콘텐츠)는 게임 시작 시 자동 해금 (효과도 적용)
func _ensure_root_nodes() -> void:
	for node_id in TechTree.free_nodes():
		if node_id not in data["unlocked_nodes"]:
			data["unlocked_nodes"].append(node_id)
		_apply_node_effect(node_id)


func get_coins() -> int:
	return int(data.get("total_earnings", 0)) - int(data.get("coins_spent", 0))


func record_order_completed(price: int) -> void:
	data["total_served"] = int(data["total_served"]) + 1
	data["total_earnings"] = int(data["total_earnings"]) + price
	_recalc_level()
	coins_changed.emit(get_coins())
	save_game()


func add_coins(amount: int, _reason: String = "") -> void:
	if amount <= 0:
		return
	data["total_earnings"] = int(data["total_earnings"]) + amount
	_recalc_level()
	coins_changed.emit(get_coins())
	save_game()


func spend_coins(amount: int) -> bool:
	if amount < 0 or get_coins() < amount:
		return false
	data["coins_spent"] = int(data["coins_spent"]) + amount
	coins_changed.emit(get_coins())
	save_game()
	return true


func refund_coins(amount: int) -> void:
	if amount <= 0:
		return
	data["coins_spent"] = maxi(0, int(data["coins_spent"]) - amount)
	coins_changed.emit(get_coins())
	save_game()


func _recalc_level() -> void:
	var earnings: int = int(data.get("total_earnings", 0))
	var served: int = int(data.get("total_served", 0))
	var score: int = earnings + served * 2
	var new_level := 1
	for i in range(LEVEL_THRESHOLDS.size()):
		if score >= LEVEL_THRESHOLDS[i]:
			new_level = i + 1
	new_level = clampi(new_level, 1, 10)
	var old: int = int(data.get("cafe_level", 1))
	data["cafe_level"] = new_level
	if new_level != old:
		level_changed.emit(new_level)
		# 메뉴 해금은 이제 브루잉 테크트리(TechTree)가 전담한다.
		# (구 _unlock_menu_for_level 레벨 자동해금은 비활성)


func get_cafe_level() -> int:
	return int(data.get("cafe_level", 1))


func _unlock_menu_for_level(level: int) -> void:
	# 음료 테크트리 — 레벨이 오를수록 새 음료 해금
	var unlocks: Dictionary = {
		2: ["mocha", "matcha"],
		3: ["cocoa"],
		4: ["cake", "coldbrew"],
		6: ["special_blend"],
		7: ["galaxy_latte"],
		8: ["neon_float"],
		10: ["signature"],
	}
	for req in unlocks:
		if level >= req:
			for menu_id in unlocks[req]:
				unlock_menu(menu_id)


func unlock_menu(menu_id: String) -> void:
	var unlocked: Array = data["unlocked_menu"]
	if menu_id not in unlocked:
		unlocked.append(menu_id)
		data["unlocked_menu"] = unlocked
		save_game()


func is_menu_unlocked(menu_id: String) -> bool:
	return menu_id in data.get("unlocked_menu", [])


# ── 브루잉 테크트리 ──────────────────────────────────────────────

func is_node_unlocked(node_id: String) -> bool:
	return node_id in data.get("unlocked_nodes", [])


func is_ingredient_unlocked(ing_id: String) -> bool:
	return ing_id in data.get("unlocked_ingredients", [])


## 노드 해금 — 골드 차감 후 효과 적용. 성공 시 true.
func unlock_tech_node(node_id: String) -> bool:
	if not TechTree.can_unlock(node_id):
		return false
	var cost: int = TechTree.node_cost(node_id)
	if cost > 0 and not spend_coins(cost):
		return false
	if node_id not in data["unlocked_nodes"]:
		data["unlocked_nodes"].append(node_id)
	_apply_node_effect(node_id)
	save_game()
	tech_changed.emit()
	return true


## 노드 타입별 실제 해금 효과 (메뉴/데코/트랙)
func _apply_node_effect(node_id: String) -> void:
	var n: Dictionary = TechTree.node(node_id)
	if n.is_empty():
		return
	var uid: String = str(n.get("unlock_id", ""))
	match str(n.get("unlock_type", "")):
		"menu":
			unlock_menu(uid)
			_unlock_recipe_ingredients(uid)
		"decor":
			own_decor(uid)
		"track":
			unlock_track(uid)


## 메뉴 노드 해금 시 그 레시피가 쓰는 재료도 함께 해금 (재료 level_req 게이트 우회)
func _unlock_recipe_ingredients(drink_id: String) -> void:
	var recipe: Dictionary = RecipeBook.recipe_for(drink_id)
	var arr: Array = data["unlocked_ingredients"]
	for cat in recipe:
		var ing: String = str(recipe[cat])
		if ing != "" and ing not in arr:
			arr.append(ing)
	data["unlocked_ingredients"] = arr


func own_decor(item_id: String, persist: bool = true) -> void:
	var owned: Array = data["owned_decor"]
	if item_id not in owned:
		owned.append(item_id)
		data["owned_decor"] = owned
		if persist:
			decor_changed.emit()
			save_game()


func owns_decor(item_id: String) -> bool:
	return item_id in data.get("owned_decor", [])


# ── 구멍① itch 유료 별도 빌드 ──────────────────────────────────────
## export 프리셋에 custom feature 'premium' 추가 시, 그 빌드에서만 전 팩 자동 해금.
## 무료 빌드: no-op(팩은 리딤 코드로만 해금). docs/PREMIUM_DELIVERY.md 참조.
func _ensure_premium_build() -> void:
	if not OS.has_feature("premium"):
		return
	var granted := false
	for pack_id in DecorCatalog.PREMIUM_PACKS:
		var pack: Dictionary = DecorCatalog.get_premium_pack(pack_id)
		for item_id in pack.get("items", []):
			if not owns_decor(item_id):
				own_decor(item_id, false)
				granted = true
		for menu_id in pack.get("menus", []):
			unlock_menu(str(menu_id))
	if granted:
		decor_changed.emit()
		save_game()


# ── 구멍③ 리워드 광고 보상 풀(여러 아이템 순환) ────────────────────
## 메인 '광고 보고 해금' 버튼이 매번 풀에서 미소유 아이템 1개를 지급 → 광고 시청 동기 ↑.
const REWARD_AD_POOL_CYBERPUNK: Array[String] = [
	"poster_album", "candle_set", "books_stack", "plant_hanging", "rug_cozy", "speaker_pair",
]
const REWARD_AD_POOL_RYOKAN: Array[String] = [
	"incense_burner", "wind_chime", "zen_rake", "moss_stone", "wagashi_plate", "speaker_washi",
]


## 다음 광고 보상 아이템. 풀을 모두 소유했으면 "" 반환(호출부가 코인 보상으로 폴백).
func next_reward_decor() -> String:
	var pool := REWARD_AD_POOL_RYOKAN if ThemeManager and ThemeManager.get_active_id() == ThemeManager.THEME_JAPANESE_RYOKAN else REWARD_AD_POOL_CYBERPUNK
	for id in pool:
		if not owns_decor(id):
			return id
	return ""


# ── 프리미엄 팩 리딤 코드 (화이트리스트 검증) ──────────────────────
# 코드: LOFI-<PACK4>-<BODY8>  (대시·대소문자 무관, 정규화 후 16자)
# PACK4: CYBR=cyberpunk, MIDN=midnight, PETS=pets
# 보안: 발급 시 tools/gen_codes.py 가 각 코드의 64비트 해시를 redeem_whitelist.txt 에 기록해
#   빌드에 동봉 → 게임은 '화이트리스트에 있는 발급된 코드'만 통과시킨다(무차별 위조 무력화).
#   추가로 연속 실패 시 30초 잠금(시도 제한). SECRET 은 해시 솔트일 뿐 1차 방어선은 화이트리스트.
const _REDEEM_SECRET := "DADON_NEONRAIN_2026"
const _REDEEM_PACKMAP := {
	"CYBR": "cyberpunk", "MIDN": "midnight", "PETS": "pets",
	"SAKU": "sakura_spring", "MOMI": "momiji_autumn", "ONSN": "onsen_twilight",
	"CERE": "tea_ceremony", "SNOW": "snow_garden",
}
const _REDEEM_WHITELIST_PATH := "res://assets/redeem_whitelist.txt"

var _redeem_whitelist: Dictionary = {}
var _redeem_wl_loaded := false
var _redeem_fail_count := 0
var _redeem_locked_until_ms := 0


func _fnv1a(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h = (h ^ s.unicode_at(i)) & 0xFFFFFFFF
		h = (h * 16777619) & 0xFFFFFFFF
	return h


## 코드 → 64비트 해시(16 hex). gen_codes.py 와 동일 알고리즘이어야 함.
func _redeem_hash(code: String) -> String:
	var a := _fnv1a(_REDEEM_SECRET + "#A#" + code)
	var b := _fnv1a(_REDEEM_SECRET + "#B#" + code)
	return "%08x%08x" % [a, b]


func _load_redeem_whitelist() -> void:
	_redeem_wl_loaded = true
	_redeem_whitelist.clear()
	if not FileAccess.file_exists(_REDEEM_WHITELIST_PATH):
		return
	var f := FileAccess.open(_REDEEM_WHITELIST_PATH, FileAccess.READ)
	if f == null:
		return
	for line in f.get_as_text().split("\n", false):
		var h := line.strip_edges().to_lower()
		if h != "" and not h.begins_with("#"):
			_redeem_whitelist[h] = true
	f.close()


## 코드 입력 → {ok, pack, count, msg}. 발급된(화이트리스트) 미사용 코드만 해당 팩 전 아이템 지급.
func redeem_pack_code(raw: String) -> Dictionary:
	var now := Time.get_ticks_msec()
	if now < _redeem_locked_until_ms:
		return {"ok": false, "msg": "REDEEM_WAIT"}
	if not _redeem_wl_loaded:
		_load_redeem_whitelist()
	var code := raw.to_upper().replace("-", "").replace(" ", "").strip_edges()
	var pack4 := code.substr(4, 4) if code.length() >= 8 else ""
	var ok_format := code.begins_with("LOFI") and code.length() == 16 and _REDEEM_PACKMAP.has(pack4)
	if not ok_format or not _redeem_whitelist.has(_redeem_hash(code)):
		_redeem_fail_count += 1
		if _redeem_fail_count >= 5:
			_redeem_locked_until_ms = now + 30000   # 5회 연속 실패 → 30초 잠금
			_redeem_fail_count = 0
		return {"ok": false, "msg": "REDEEM_INVALID"}
	_redeem_fail_count = 0
	var redeemed: Array = data.get("redeemed_codes", [])
	if code in redeemed:
		return {"ok": false, "msg": "REDEEM_USED"}
	var pack_id: String = _REDEEM_PACKMAP[pack4]
	var pack: Dictionary = DecorCatalog.get_premium_pack(pack_id)
	var items: Array = pack.get("items", [])
	for item_id in items:
		own_decor(item_id, false)
	for menu_id in pack.get("menus", []):
		unlock_menu(str(menu_id))
	redeemed.append(code)
	data["redeemed_codes"] = redeemed
	decor_changed.emit()
	save_game()
	return {"ok": true, "pack": pack_id, "count": items.size(), "msg": "REDEEM_OK"}


func can_use_decor(item: Resource) -> bool:
	if item == null:
		return false
	if owns_decor(item.id):
		return true
	if item.is_premium and item.premium_pack != "":
		return false
	if item.reward_ad_unlock and item.id in data.get("reward_unlocked_decor", []):
		return true
	return item.price == 0 and get_cafe_level() >= item.level_req


func unlock_reward_decor(item_id: String) -> void:
	# 근본 방어: 무료 지급 경로(초대/광고 보상)로는 프리미엄 팩 아이템 지급 금지
	# (프리미엄 정품 지급은 redeem_pack_code / _ensure_premium_build 가 own_decor 직접 호출)
	var it: Resource = DecorCatalog.get_item(item_id)
	if it != null and bool(it.get("is_premium")) and str(it.get("premium_pack")) != "":
		push_warning("프리미엄 아이템은 무료 보상으로 지급 불가: %s" % item_id)
		return
	var arr: Array = data["reward_unlocked_decor"]
	if item_id not in arr:
		arr.append(item_id)
		data["reward_unlocked_decor"] = arr
	own_decor(item_id)
	decor_changed.emit()
	save_game()


func set_active_surface(category: String, item_id: String) -> void:
	if category == "wallpaper":
		data["active_wallpaper"] = item_id
	elif category == "floor":
		data["active_floor"] = item_id
	own_decor(item_id)
	decor_changed.emit()
	save_game()


func get_active_surface(category: String) -> String:
	if category == "wallpaper":
		return str(data.get("active_wallpaper", "wp_neon_pink"))
	if category == "floor":
		return str(data.get("active_floor", "fl_checker"))
	return ""


func place_decor(cell_key: String, item_id: String, flip: bool = false) -> void:
	var placed: Dictionary = data["placed_decor"]
	placed[cell_key] = item_id
	data["placed_decor"] = placed
	var flipped: Dictionary = data.get("flipped_decor", {})
	if flip:
		flipped[cell_key] = true
	else:
		flipped.erase(cell_key)
	data["flipped_decor"] = flipped
	own_decor(item_id)
	decor_changed.emit()
	save_game()


func remove_placed(cell_key: String) -> String:
	var placed: Dictionary = data["placed_decor"]
	if not placed.has(cell_key):
		return ""
	var item_id: String = placed[cell_key]
	placed.erase(cell_key)
	data["placed_decor"] = placed
	var flipped: Dictionary = data.get("flipped_decor", {})
	flipped.erase(cell_key)
	data["flipped_decor"] = flipped
	decor_changed.emit()
	save_game()
	return item_id


func get_placed_decor() -> Dictionary:
	return data.get("placed_decor", {})


func is_decor_flipped(cell_key: String) -> bool:
	return bool(data.get("flipped_decor", {}).get(cell_key, false))


func get_collection_percent() -> float:
	# 프리미엄/초대 전용 아이템은 도감 분모에서 제외 → 무료 플레이도 100% 달성 가능
	var total := 0
	var owned_count := 0
	for id in DecorCatalog.items:
		var it: Resource = DecorCatalog.items[id]
		if it != null and bool(it.get("is_premium")) and str(it.get("premium_pack")) != "":
			continue
		if id == INVITE_REWARD_DECOR:
			continue
		total += 1
		if owns_decor(id):
			owned_count += 1
	if total == 0:
		return 0.0
	return float(owned_count) / float(total) * 100.0


func unlock_achievement(ach_id: String, coin_reward: int = 0) -> bool:
	var achs: Array = data["achievements"]
	if ach_id in achs:
		return false
	achs.append(ach_id)
	data["achievements"] = achs
	if coin_reward > 0:
		add_coins(coin_reward, ach_id)
	else:
		save_game()
	return true


func has_achievement(ach_id: String) -> bool:
	return ach_id in data.get("achievements", [])


func record_yt_click() -> void:
	data["yt_clicks"] = int(data.get("yt_clicks", 0)) + 1
	save_game()


func is_invited() -> bool:
	return bool(data.get("invited", false))


## 친구 초대 보상 지급(최초 1회만 true 반환)
func claim_invite_reward() -> bool:
	if is_invited():
		return false
	data["invited"] = true
	unlock_reward_decor(INVITE_REWARD_DECOR)
	add_coins(INVITE_REWARD_COINS, "invite")
	save_game()
	return true


func set_playlist_index(index: int) -> void:
	data["playlist_index"] = index
	save_game()


func set_volume_db(db: float) -> void:
	data["volume_db"] = db
	save_game()


func unlock_track(track_id: String) -> void:
	var unlocked: Array = data["unlocked_tracks"]
	if track_id not in unlocked:
		unlocked.append(track_id)
		data["unlocked_tracks"] = unlocked
		save_game()


func is_track_unlocked(track_id: String) -> bool:
	return track_id in data.get("unlocked_tracks", [])


func set_ambient_mode(enabled: bool) -> void:
	data["ambient_mode"] = enabled
	save_game()


func is_ambient_mode() -> bool:
	return bool(data.get("ambient_mode", false))


func set_ads_enabled(enabled: bool) -> void:
	data["ads_enabled"] = enabled
	save_game()


func are_ads_enabled() -> bool:
	return bool(data.get("ads_enabled", true))
extends RefCounted
class_name CyberpunkTechData

const BRANCHES := {
	"espresso": {"name": "에스프레소 로드", "icon": "☕", "order": 0},
	"tea":      {"name": "티 & 디저트",    "icon": "🍵", "order": 1},
	"neon":     {"name": "네온 시그니처",  "icon": "🌈", "order": 2},
	"mood":     {"name": "무드 스테이지",  "icon": "🎵", "order": 3},
	"barista":  {"name": "바리스타 바",    "icon": "🧋", "order": 4},
}

# tier -> 골드 비용 (cost 필드를 안 주면 이 표를 사용)
const TIER_COST := {0: 0, 1: 30, 2: 70, 3: 130, 4: 220, 5: 350, 6: 600}

# 12곡 앨범 (music_player 와 공유). 시작부터 전부 자유 재생 — 테크트리 해금 아님.
const TRACK_PATHS := {
	"track_01": "res://assets/audio/lofi_track_01.ogg",
	"track_02": "res://assets/audio/lofi_track_02.ogg",
	"track_03": "res://assets/audio/lofi_track_03.ogg",
	"track_04": "res://assets/audio/lofi_track_04.ogg",
	"track_05": "res://assets/audio/lofi_track_05.ogg",
	"track_06": "res://assets/audio/lofi_track_06.ogg",
	"track_07": "res://assets/audio/lofi_track_07.ogg",
	"track_08": "res://assets/audio/lofi_track_08.ogg",
	"track_09": "res://assets/audio/lofi_track_09.ogg",
	"track_10": "res://assets/audio/lofi_track_10.ogg",
	"track_11": "res://assets/audio/lofi_track_11.ogg",
	"track_12": "res://assets/audio/lofi_track_12.ogg",
	"track_13": "res://assets/audio/lofi_track_13.ogg",
	"track_14": "res://assets/audio/lofi_track_14.ogg",
	"track_15": "res://assets/audio/lofi_track_15.ogg",
	"track_16": "res://assets/audio/lofi_track_16.ogg",
	"track_17": "res://assets/audio/lofi_track_17.ogg",
	"track_18": "res://assets/audio/lofi_track_18.ogg",
	"track_19": "res://assets/audio/lofi_track_19.ogg",
	"track_20": "res://assets/audio/lofi_track_20.ogg",
	"track_21": "res://assets/audio/lofi_track_21.ogg",
	"track_22": "res://assets/audio/lofi_track_22.ogg",
	"track_23": "res://assets/audio/lofi_track_23.ogg",
	"track_24": "res://assets/audio/lofi_track_24.ogg",
}

# node id -> {name, branch, tier, unlock_type, unlock_id, requires:[node_id...]}
# unlock_type: "menu" | "decor" | "track"
# cost 미지정 시 TIER_COST[tier] 사용.
const NODES := {
	# ── ☕ 에스프레소 로드 (메뉴5 + 데코8) ──
	"americano":   {"name": "아메리카노", "branch": "espresso", "tier": 0, "unlock_type": "menu",  "unlock_id": "americano",   "requires": []},
	"latte":       {"name": "라떼",       "branch": "espresso", "tier": 0, "unlock_type": "menu",  "unlock_id": "latte",       "requires": ["americano"]},
	"cnt_classic": {"name": "클래식 카운터", "branch": "espresso", "tier": 0, "unlock_type": "decor", "unlock_id": "cnt_classic", "requires": ["americano"]},
	"neon_open":   {"name": "OPEN 네온사인", "branch": "espresso", "tier": 0, "unlock_type": "decor", "unlock_id": "neon_open",   "requires": ["cnt_classic"]},
	"stool_bar":   {"name": "바 스툴",    "branch": "espresso", "tier": 1, "unlock_type": "decor", "unlock_id": "stool_bar",   "requires": ["cnt_classic"]},
	"tbl_round":   {"name": "라운드 테이블", "branch": "espresso", "tier": 1, "unlock_type": "decor", "unlock_id": "tbl_round",   "requires": ["cnt_classic"]},
	"chair_soft":  {"name": "소프트 의자", "branch": "espresso", "tier": 2, "unlock_type": "decor", "unlock_id": "chair_soft",  "requires": ["tbl_round"]},
	"coldbrew":    {"name": "콜드브루",   "branch": "espresso", "tier": 2, "unlock_type": "menu",  "unlock_id": "coldbrew",    "requires": ["latte"]},
	"neon_coffee": {"name": "COFFEE 네온", "branch": "espresso", "tier": 2, "unlock_type": "decor", "unlock_id": "neon_coffee", "requires": ["neon_open"]},
	"mocha":       {"name": "모카",       "branch": "espresso", "tier": 3, "unlock_type": "menu",  "unlock_id": "mocha",       "requires": ["coldbrew"]},
	"sofa_corner": {"name": "코너 소파",  "branch": "espresso", "tier": 3, "unlock_type": "decor", "unlock_id": "sofa_corner", "requires": ["chair_soft"]},
	"booth_neon":  {"name": "네온 부스석", "branch": "espresso", "tier": 4, "unlock_type": "decor", "unlock_id": "booth_neon",  "requires": ["sofa_corner"]},
	"special_blend": {"name": "스페셜 블렌드", "branch": "espresso", "tier": 4, "unlock_type": "menu", "unlock_id": "special_blend", "requires": ["mocha"]},

	# ── 🍵 티 & 디저트 (메뉴4 + 식물7 + 소품2) ──
	"tea":            {"name": "허브티",  "branch": "tea", "tier": 0, "unlock_type": "menu",  "unlock_id": "tea",            "requires": []},
	"plant_monstera": {"name": "몬스테라", "branch": "tea", "tier": 1, "unlock_type": "decor", "unlock_id": "plant_monstera", "requires": ["tea"]},
	"plant_succulent":{"name": "다육이",  "branch": "tea", "tier": 1, "unlock_type": "decor", "unlock_id": "plant_succulent","requires": ["tea"]},
	"plant_cactus":   {"name": "선인장",  "branch": "tea", "tier": 1, "unlock_type": "decor", "unlock_id": "plant_cactus",   "requires": ["plant_monstera"]},
	"matcha":         {"name": "말차 라떼", "branch": "tea", "tier": 2, "unlock_type": "menu",  "unlock_id": "matcha",        "requires": ["tea"]},
	"plant_flower":   {"name": "꽃병",    "branch": "tea", "tier": 2, "unlock_type": "decor", "unlock_id": "plant_flower",   "requires": ["plant_succulent"]},
	"plant_hanging":  {"name": "행잉 플랜트", "branch": "tea", "tier": 2, "unlock_type": "decor", "unlock_id": "plant_hanging", "requires": ["plant_cactus"]},
	"cocoa":          {"name": "코코아",  "branch": "tea", "tier": 3, "unlock_type": "menu",  "unlock_id": "cocoa",         "requires": ["matcha"]},
	"books_stack":    {"name": "책 더미", "branch": "tea", "tier": 3, "unlock_type": "decor", "unlock_id": "books_stack",   "requires": ["plant_flower"]},
	"plant_palm":     {"name": "야자수",  "branch": "tea", "tier": 3, "unlock_type": "decor", "unlock_id": "plant_palm",     "requires": ["plant_hanging"]},
	"cake":           {"name": "네온 케이크", "branch": "tea", "tier": 4, "unlock_type": "menu",  "unlock_id": "cake",        "requires": ["cocoa"]},
	"candle_set":     {"name": "캔들 세트", "branch": "tea", "tier": 4, "unlock_type": "decor", "unlock_id": "candle_set",   "requires": ["books_stack"]},
	"plant_bonsai":   {"name": "분재",    "branch": "tea", "tier": 4, "unlock_type": "decor", "unlock_id": "plant_bonsai",   "requires": ["plant_palm"]},

	# ── 🌈 네온 시그니처 (메뉴3 + 데코10) ──
	"wp_neon_pink":   {"name": "네온 핑크 벽지", "branch": "neon", "tier": 0, "unlock_type": "decor", "unlock_id": "wp_neon_pink", "requires": []},
	"fl_checker":     {"name": "체커 타일 바닥", "branch": "neon", "tier": 0, "unlock_type": "decor", "unlock_id": "fl_checker",   "requires": ["wp_neon_pink"]},
	"wp_woodtone":    {"name": "우드톤 벽지",   "branch": "neon", "tier": 1, "unlock_type": "decor", "unlock_id": "wp_woodtone",  "requires": ["wp_neon_pink"]},
	"neon_heart":     {"name": "하트 네온",     "branch": "neon", "tier": 1, "unlock_type": "decor", "unlock_id": "neon_heart",   "requires": ["wp_neon_pink"]},
	"neon_drink":     {"name": "칵테일 네온",   "branch": "neon", "tier": 2, "unlock_type": "decor", "unlock_id": "neon_drink",   "requires": ["fl_checker"]},
	"rug_cozy":       {"name": "코지 러그",     "branch": "neon", "tier": 2, "unlock_type": "decor", "unlock_id": "rug_cozy",     "requires": ["wp_woodtone"]},
	"neon_coffee_sign": {"name": "커피 네온 간판", "branch": "neon", "tier": 2, "unlock_type": "decor", "unlock_id": "neon_coffee_sign", "requires": ["neon_heart"]},
	"cat_window":     {"name": "창가 고양이",   "branch": "neon", "tier": 3, "unlock_type": "decor", "unlock_id": "cat_window",   "requires": ["rug_cozy"]},
	"neon_ramen":     {"name": "라멘 네온",     "branch": "neon", "tier": 3, "unlock_type": "decor", "unlock_id": "neon_ramen",   "requires": ["neon_coffee_sign"]},
	"galaxy_latte":   {"name": "갤럭시 라떼",   "branch": "neon", "tier": 4, "unlock_type": "menu",  "unlock_id": "galaxy_latte", "requires": ["neon_ramen"]},
	"dog_sleepy":     {"name": "잠꾸러기 강아지", "branch": "neon", "tier": 4, "unlock_type": "decor", "unlock_id": "dog_sleepy",  "requires": ["cat_window"]},
	"neon_float":     {"name": "네온 플로트",   "branch": "neon", "tier": 5, "unlock_type": "menu",  "unlock_id": "neon_float",   "requires": ["galaxy_latte"]},
	"signature":      {"name": "시그니처",     "branch": "neon", "tier": 6, "unlock_type": "menu",  "unlock_id": "signature",    "requires": ["neon_float"]},

	# ── 🎵 무드 스테이지 (오디오/앰비언스 데코) — 음악 12곡은 테크트리 밖, 시작부터 자유재생 ──
	"speaker_pair":{"name": "스피커 한 쌍", "branch": "mood", "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "speaker_pair", "requires": []},
	"neon_music":  {"name": "뮤직 네온",    "branch": "mood", "tier": 2, "cost": 40, "unlock_type": "decor", "unlock_id": "neon_music",  "requires": ["speaker_pair"]},
	"poster_album":{"name": "앨범 포스터",  "branch": "mood", "tier": 3, "cost": 50, "unlock_type": "decor", "unlock_id": "poster_album", "requires": ["neon_music"]},

	# ── 🧋 바리스타 바 (카페 장비 데코 — AI 생성, 저비용/얕은 트리로 초반 접근) ──
	"coffee_grinder":   {"name": "Coffee Grinder",   "branch": "barista", "tier": 1, "cost": 20, "unlock_type": "decor", "unlock_id": "coffee_grinder",   "requires": []},
	"tea_set":          {"name": "Tea Brewing Set",  "branch": "barista", "tier": 1, "cost": 20, "unlock_type": "decor", "unlock_id": "tea_set",          "requires": []},
	"bean_sacks":       {"name": "Coffee Bean Sacks","branch": "barista", "tier": 2, "cost": 30, "unlock_type": "decor", "unlock_id": "bean_sacks",       "requires": ["coffee_grinder"]},
	"mug_rack":         {"name": "Mug Rack",         "branch": "barista", "tier": 2, "cost": 30, "unlock_type": "decor", "unlock_id": "mug_rack",         "requires": ["tea_set"]},
	"blender":          {"name": "Smoothie Blender", "branch": "barista", "tier": 3, "cost": 40, "unlock_type": "decor", "unlock_id": "blender",          "requires": ["bean_sacks"]},
	"pour_over":        {"name": "Pour-Over Station","branch": "barista", "tier": 3, "cost": 45, "unlock_type": "decor", "unlock_id": "pour_over",        "requires": ["bean_sacks"]},
	"pastry_case":      {"name": "Pastry Case",      "branch": "barista", "tier": 4, "cost": 55, "unlock_type": "decor", "unlock_id": "pastry_case",      "requires": ["mug_rack"]},
	"espresso_machine": {"name": "Espresso Machine", "branch": "barista", "tier": 4, "cost": 70, "unlock_type": "decor", "unlock_id": "espresso_machine", "requires": ["pour_over"]},

	# ── 카페 오브젝트 추가 10종 (AI 생성, 저비용 + 얕은 선행=무료 루트 노드 연결로 초반 해금) ──
	"coffee_table":    {"name": "Coffee Table",    "branch": "espresso", "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "coffee_table",    "requires": ["latte"]},
	"water_dispenser": {"name": "Water Dispenser", "branch": "espresso", "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "water_dispenser", "requires": ["latte"]},
	"cake_stand":      {"name": "Cake Stand",      "branch": "tea",      "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "cake_stand",      "requires": ["tea"]},
	"bookshelf":       {"name": "Bookshelf",       "branch": "tea",      "tier": 1, "cost": 35, "unlock_type": "decor", "unlock_id": "bookshelf",       "requires": ["tea"]},
	"neon_arrow":      {"name": "Neon Arrow Sign", "branch": "neon",     "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "neon_arrow",      "requires": ["wp_neon_pink"]},
	"fairy_lights":    {"name": "Fairy Lights",    "branch": "neon",     "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "fairy_lights",    "requires": ["wp_neon_pink"]},
	"jukebox":         {"name": "Neon Jukebox",    "branch": "mood",     "tier": 2, "cost": 35, "unlock_type": "decor", "unlock_id": "jukebox",         "requires": ["speaker_pair"]},
	"floor_lamp":      {"name": "Floor Lamp",      "branch": "mood",     "tier": 2, "cost": 30, "unlock_type": "decor", "unlock_id": "floor_lamp",      "requires": ["speaker_pair"]},
	"chalkboard_menu": {"name": "Chalkboard Menu", "branch": "barista",  "tier": 2, "cost": 30, "unlock_type": "decor", "unlock_id": "chalkboard_menu", "requires": ["coffee_grinder"]},
	"wall_clock":      {"name": "Wall Clock",      "branch": "barista",  "tier": 1, "cost": 25, "unlock_type": "decor", "unlock_id": "wall_clock",      "requires": ["tea_set"]},
}

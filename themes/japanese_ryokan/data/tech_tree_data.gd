extends RefCounted
class_name RyokanTechData
## Japanese ryokan theme — 60-node tech tree (matcha/garden/tatami/onsen/omotenashi).

const BRANCHES := {
	"matcha":      {"name": "抹茶の道",     "icon": "🍵", "order": 0},
	"garden":      {"name": "庭園と四季",   "icon": "🌸", "order": 1},
	"tatami":      {"name": "畳の間",       "icon": "🏯", "order": 2},
	"onsen":       {"name": "温泉と湯",     "icon": "♨️", "order": 3},
	"omotenashi":  {"name": "おもてなし",   "icon": "🎋", "order": 4},
}

const TIER_COST := {0: 0, 1: 30, 2: 70, 3: 130, 4: 220, 5: 350, 6: 600}

const TRACK_PATHS := {
	"track_01": "res://themes/japanese_ryokan/audio/healing_track_01.ogg",
	"track_02": "res://themes/japanese_ryokan/audio/healing_track_02.ogg",
	"track_03": "res://themes/japanese_ryokan/audio/healing_track_03.ogg",
	"track_04": "res://themes/japanese_ryokan/audio/healing_track_04.ogg",
	"track_05": "res://themes/japanese_ryokan/audio/healing_track_05.ogg",
	"track_06": "res://themes/japanese_ryokan/audio/healing_track_06.ogg",
	"track_07": "res://themes/japanese_ryokan/audio/healing_track_07.ogg",
	"track_08": "res://themes/japanese_ryokan/audio/healing_track_08.ogg",
	"track_09": "res://themes/japanese_ryokan/audio/healing_track_09.ogg",
	"track_10": "res://themes/japanese_ryokan/audio/healing_track_10.ogg",
	"track_11": "res://themes/japanese_ryokan/audio/healing_track_11.ogg",
	"track_12": "res://themes/japanese_ryokan/audio/healing_track_12.ogg",
	"track_13": "res://themes/japanese_ryokan/audio/healing_track_13.ogg",
	"track_14": "res://themes/japanese_ryokan/audio/healing_track_14.ogg",
	"track_15": "res://themes/japanese_ryokan/audio/healing_track_15.ogg",
	"track_16": "res://themes/japanese_ryokan/audio/healing_track_16.ogg",
	"track_17": "res://themes/japanese_ryokan/audio/healing_track_17.ogg",
	"track_18": "res://themes/japanese_ryokan/audio/healing_track_18.ogg",
	"track_19": "res://themes/japanese_ryokan/audio/healing_track_19.ogg",
	"track_20": "res://themes/japanese_ryokan/audio/healing_track_20.ogg",
	"track_21": "res://themes/japanese_ryokan/audio/healing_track_21.ogg",
	"track_22": "res://themes/japanese_ryokan/audio/healing_track_22.ogg",
	"track_23": "res://themes/japanese_ryokan/audio/healing_track_23.ogg",
	"track_24": "res://themes/japanese_ryokan/audio/healing_track_24.ogg",
}

const NODES := {
	# ── 🍵 抹茶の道 (메뉴4 + 데코8) ──
	"usucha":           {"name": "薄茶",           "branch": "matcha", "tier": 0, "unlock_type": "menu",  "unlock_id": "usucha",           "requires": []},
	"matcha_latte":     {"name": "抹茶ラテ",       "branch": "matcha", "tier": 1, "unlock_type": "menu",  "unlock_id": "matcha_latte",     "requires": ["usucha"]},
	"tea_grinder":      {"name": "茶臼",           "branch": "matcha", "tier": 1, "cost": 20, "unlock_type": "decor", "unlock_id": "tea_grinder",      "requires": ["usucha"]},
	"matcha_bowl_set":  {"name": "茶碗セット",     "branch": "matcha", "tier": 1, "cost": 25, "unlock_type": "decor", "unlock_id": "matcha_bowl_set",  "requires": ["usucha"]},
	"koicha":           {"name": "濃茶",           "branch": "matcha", "tier": 2, "unlock_type": "menu",  "unlock_id": "koicha",           "requires": ["matcha_latte"]},
	"tea_whisk_stand":  {"name": "茶筅立て",       "branch": "matcha", "tier": 2, "cost": 25, "unlock_type": "decor", "unlock_id": "tea_whisk_stand",  "requires": ["matcha_bowl_set"]},
	"hojicha_latte":    {"name": "ほうじ茶ラテ",   "branch": "matcha", "tier": 3, "unlock_type": "menu",  "unlock_id": "hojicha_latte",    "requires": ["koicha"]},
	"wagashi_plate":    {"name": "和菓子皿",       "branch": "matcha", "tier": 3, "cost": 30, "unlock_type": "decor", "unlock_id": "wagashi_plate",    "requires": ["tea_grinder"]},
	"genmaicha":        {"name": "玄米茶",         "branch": "matcha", "tier": 4, "unlock_type": "menu",  "unlock_id": "genmaicha",        "requires": ["hojicha_latte"]},
	"tea_caddy":        {"name": "茶入",           "branch": "matcha", "tier": 4, "cost": 35, "unlock_type": "decor", "unlock_id": "tea_caddy",        "requires": ["tea_whisk_stand"]},
	"matcha_affogato":  {"name": "抹茶アフォガート","branch": "matcha", "tier": 5, "unlock_type": "menu",  "unlock_id": "matcha_affogato",  "requires": ["genmaicha"]},
	"signature_matcha": {"name": "旅館抹茶",       "branch": "matcha", "tier": 6, "unlock_type": "menu",  "unlock_id": "signature_matcha", "requires": ["matcha_affogato"]},

	# ── 🌸 庭園と四季 (메뉴2 + 데코10) ──
	"lantern_welcome":  {"name": "迎え提灯",       "branch": "garden", "tier": 0, "unlock_type": "decor", "unlock_id": "lantern_welcome",  "requires": []},
	"plant_bamboo":     {"name": "竹",             "branch": "garden", "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "plant_bamboo",     "requires": ["lantern_welcome"]},
	"stone_lantern":    {"name": "石灯籠",         "branch": "garden", "tier": 1, "unlock_type": "decor", "unlock_id": "stone_lantern",    "requires": ["lantern_welcome"]},
	"moss_stone":       {"name": "苔石",           "branch": "garden", "tier": 1, "cost": 25, "unlock_type": "decor", "unlock_id": "moss_stone",       "requires": ["plant_bamboo"]},
	"koi_pond_edge":    {"name": "錦鯉池",         "branch": "garden", "tier": 2, "unlock_type": "decor", "unlock_id": "koi_pond_edge",    "requires": ["stone_lantern"]},
	"zen_rake":         {"name": "枯山水レーキ",   "branch": "garden", "tier": 2, "cost": 30, "unlock_type": "decor", "unlock_id": "zen_rake",         "requires": ["moss_stone"]},
	"bonsai_pine":      {"name": "黒松盆栽",       "branch": "garden", "tier": 2, "unlock_type": "decor", "unlock_id": "bonsai_pine",      "requires": ["plant_bamboo"]},
	"ume_branch":       {"name": "梅の枝",         "branch": "garden", "tier": 3, "cost": 50, "unlock_type": "decor", "unlock_id": "ume_branch",       "requires": ["bonsai_pine"]},
	"torii_mini":       {"name": "ミニ鳥居",       "branch": "garden", "tier": 3, "unlock_type": "decor", "unlock_id": "torii_mini",       "requires": ["koi_pond_edge"]},
	"garden_bridge":    {"name": "小橋",           "branch": "garden", "tier": 4, "unlock_type": "decor", "unlock_id": "garden_bridge",    "requires": ["torii_mini"]},
	"lotus_pond":       {"name": "蓮池",           "branch": "garden", "tier": 4, "unlock_type": "decor", "unlock_id": "lotus_pond",       "requires": ["garden_bridge"]},
	"sakura_branch":    {"name": "桜の枝",         "branch": "garden", "tier": 5, "cost": 60, "unlock_type": "decor", "unlock_id": "sakura_branch",    "requires": ["ume_branch"]},

	# ── 🏯 畳の間 (데코12) ──
	"wp_washi_cream":   {"name": "和紙クリーム壁", "branch": "tatami", "tier": 0, "unlock_type": "decor", "unlock_id": "wp_washi_cream",   "requires": []},
	"fl_tatami":        {"name": "畳フロア",       "branch": "tatami", "tier": 0, "unlock_type": "decor", "unlock_id": "fl_tatami",        "requires": ["wp_washi_cream"]},
	"shoji_panel":      {"name": "障子",           "branch": "tatami", "tier": 1, "unlock_type": "decor", "unlock_id": "shoji_panel",      "requires": ["wp_washi_cream"]},
	"wp_indigo":        {"name": "藍染壁",         "branch": "tatami", "tier": 1, "unlock_type": "decor", "unlock_id": "wp_indigo",        "requires": ["wp_washi_cream"]},
	"chabudai":         {"name": "ちゃぶ台",       "branch": "tatami", "tier": 1, "unlock_type": "decor", "unlock_id": "chabudai",         "requires": ["fl_tatami"]},
	"fl_stone_path":    {"name": "石畳",           "branch": "tatami", "tier": 2, "unlock_type": "decor", "unlock_id": "fl_stone_path",    "requires": ["fl_tatami"]},
	"chair_zabuton":    {"name": "座布団",         "branch": "tatami", "tier": 2, "cost": 35, "unlock_type": "decor", "unlock_id": "chair_zabuton",    "requires": ["chabudai"]},
	"tbl_zabuton":      {"name": "座卓セット",     "branch": "tatami", "tier": 2, "unlock_type": "decor", "unlock_id": "tbl_zabuton",      "requires": ["chabudai"]},
	"wp_moss":          {"name": "苔壁",           "branch": "tatami", "tier": 3, "unlock_type": "decor", "unlock_id": "wp_moss",          "requires": ["wp_indigo"]},
	"sofa_engawa":      {"name": "縁側ソファ",     "branch": "tatami", "tier": 3, "unlock_type": "decor", "unlock_id": "sofa_engawa",      "requires": ["chair_zabuton"]},
	"fl_zen_gravel":    {"name": "枯山水砂",       "branch": "tatami", "tier": 4, "unlock_type": "decor", "unlock_id": "fl_zen_gravel",    "requires": ["fl_stone_path"]},
	"engawa_bench":     {"name": "縁側ベンチ",     "branch": "tatami", "tier": 4, "cost": 90, "unlock_type": "decor", "unlock_id": "engawa_bench",     "requires": ["sofa_engawa"]},

	# ── ♨️ 温泉と湯 (메뉴2 + 데코8) ──
	"yuzu_tea":         {"name": "柚子茶",         "branch": "onsen", "tier": 0, "unlock_type": "menu",  "unlock_id": "yuzu_tea",         "requires": []},
	"water_basin":      {"name": "手水鉢",         "branch": "onsen", "tier": 1, "cost": 30, "unlock_type": "decor", "unlock_id": "water_basin",      "requires": ["yuzu_tea"]},
	"lantern_paper":    {"name": "行灯",           "branch": "onsen", "tier": 1, "unlock_type": "decor", "unlock_id": "lantern_paper",    "requires": ["yuzu_tea"]},
	"hot_spring_steam": {"name": "湯気演出",       "branch": "onsen", "tier": 2, "unlock_type": "decor", "unlock_id": "hot_spring_steam", "requires": ["water_basin"]},
	"amazake":          {"name": "甘酒",           "branch": "onsen", "tier": 2, "unlock_type": "menu",  "unlock_id": "amazake",          "requires": ["yuzu_tea"]},
	"lantern_path":     {"name": "庭園灯",         "branch": "onsen", "tier": 2, "unlock_type": "decor", "unlock_id": "lantern_path",     "requires": ["lantern_paper"]},
	"speaker_washi":    {"name": "和紙スピーカー", "branch": "onsen", "tier": 3, "cost": 100, "unlock_type": "decor", "unlock_id": "speaker_washi",    "requires": ["hot_spring_steam"]},
	"washi_lamp":       {"name": "和紙ランプ",     "branch": "onsen", "tier": 3, "unlock_type": "decor", "unlock_id": "washi_lamp",       "requires": ["lantern_path"]},
	"shamisen_stand":   {"name": "三味線",         "branch": "onsen", "tier": 4, "unlock_type": "decor", "unlock_id": "shamisen_stand",   "requires": ["speaker_washi"]},
	"koto_corner":      {"name": "琴コーナー",     "branch": "onsen", "tier": 5, "unlock_type": "decor", "unlock_id": "koto_corner",      "requires": ["shamisen_stand"]},

	# ── 🎋 おもてなし (메뉴2 + 데코12) ──
	"cnt_wooden":       {"name": "木製カウンター", "branch": "omotenashi", "tier": 0, "unlock_type": "decor", "unlock_id": "cnt_wooden",       "requires": []},
	"kyusu_set":        {"name": "急須セット",     "branch": "omotenashi", "tier": 1, "unlock_type": "decor", "unlock_id": "kyusu_set",        "requires": ["cnt_wooden"]},
	"incense_burner":   {"name": "香炉",           "branch": "omotenashi", "tier": 1, "cost": 25, "unlock_type": "decor", "unlock_id": "incense_burner",   "requires": ["cnt_wooden"]},
	"shelf_tea":        {"name": "茶棚",           "branch": "omotenashi", "tier": 1, "unlock_type": "decor", "unlock_id": "shelf_tea",        "requires": ["cnt_wooden"]},
	"warabi_mochi":     {"name": "わらび餅",       "branch": "omotenashi", "tier": 2, "unlock_type": "menu",  "unlock_id": "warabi_mochi",     "requires": ["kyusu_set"]},
	"scroll_calligraphy":{"name": "掛軸",          "branch": "omotenashi", "tier": 2, "unlock_type": "decor", "unlock_id": "scroll_calligraphy","requires": ["incense_burner"]},
	"noren_curtain":    {"name": "暖簾",           "branch": "omotenashi", "tier": 2, "cost": 55, "unlock_type": "decor", "unlock_id": "noren_curtain",    "requires": ["shelf_tea"]},
	"wind_chime":       {"name": "風鈴",           "branch": "omotenashi", "tier": 3, "cost": 40, "unlock_type": "decor", "unlock_id": "wind_chime",       "requires": ["scroll_calligraphy"]},
	"rug_tatami":       {"name": "畳ラグ",         "branch": "omotenashi", "tier": 3, "unlock_type": "decor", "unlock_id": "rug_tatami",       "requires": ["noren_curtain"]},
	"tea_ceremony_shelf":{"name": "茶道棚",        "branch": "omotenashi", "tier": 4, "unlock_type": "decor", "unlock_id": "tea_ceremony_shelf","requires": ["wind_chime"]},
	"futon_stack":      {"name": "布団山",         "branch": "omotenashi", "tier": 4, "cost": 70, "unlock_type": "decor", "unlock_id": "futon_stack",      "requires": ["rug_tatami"]},
	"geta_rack":        {"name": "下駄棚",         "branch": "omotenashi", "tier": 5, "cost": 30, "unlock_type": "decor", "unlock_id": "geta_rack",        "requires": ["futon_stack"]},
	"zabuton_pair":     {"name": "座布団ペア",     "branch": "omotenashi", "tier": 5, "cost": 40, "unlock_type": "decor", "unlock_id": "zabuton_pair",     "requires": ["tea_ceremony_shelf"]},
	"omotenashi_set":   {"name": "おもてなし膳",   "branch": "omotenashi", "tier": 6, "unlock_type": "menu",  "unlock_id": "omotenashi_set",   "requires": ["warabi_mochi", "geta_rack"]},
}
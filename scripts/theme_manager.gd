extends Node
## Autoload: active theme registry + path/YT/tech-tree delegation.
## Load order: MUST be first autoload (before DecorCatalog, TechTree, SaveManager).

signal theme_changing(old_id: String, new_id: String)
signal theme_changed(theme_id: String)
signal theme_ready(theme_id: String)

const THEME_CYBERPUNK := "cyberpunk"
const THEME_JAPANESE_RYOKAN := "japanese_ryokan"
const THEME_IDS: Array[String] = [THEME_CYBERPUNK, THEME_JAPANESE_RYOKAN]
const DEFAULT_THEME_ID := THEME_JAPANESE_RYOKAN

const _CyberpunkTech := preload("res://themes/cyberpunk/data/tech_tree_data.gd")
const _RyokanTech := preload("res://themes/japanese_ryokan/data/tech_tree_data.gd")
const _CyberpunkDecorIndex := preload("res://scripts/decor_index.gd")
const _RyokanDecorIndex := preload("res://themes/japanese_ryokan/data/decor_index.gd")
const _CyberpunkBg := preload("res://scenes/CafeBackground.tscn")
const _RyokanBg := preload("res://themes/japanese_ryokan/scenes/RyokanBackground.tscn")

## PureFlow.Aesthetic — 일본 힐링 YT 채널 (테마별 URL)
const YT_PUREFLOW_CHANNEL := "https://www.youtube.com/@PureFlowAesthetic"
const YT_NEON_CHANNEL := "https://www.youtube.com/@NeonRainRefuge"

var _active_id: String = DEFAULT_THEME_ID
var _tech_script: Variant = null


func _ready() -> void:
	_apply_theme(DEFAULT_THEME_ID, false)


## SaveManager._ready() 마지막에 호출 — autoload 순서 보장
func apply_saved_theme() -> void:
	var saved := DEFAULT_THEME_ID
	if SaveManager and SaveManager.data.has("active_theme"):
		saved = str(SaveManager.data.get("active_theme", DEFAULT_THEME_ID))
	if saved not in THEME_IDS:
		saved = DEFAULT_THEME_ID
	if saved != _active_id:
		set_theme(saved, false)
	theme_ready.emit(_active_id)


func get_active_id() -> String:
	return _active_id


func is_valid_theme(theme_id: String) -> bool:
	return theme_id in THEME_IDS


func set_theme(theme_id: String, persist: bool = true) -> bool:
	if theme_id == _active_id or theme_id not in THEME_IDS:
		return false
	var old := _active_id
	theme_changing.emit(old, theme_id)
	if SaveManager:
		SaveManager.flush_theme_progress(old)
	_active_id = theme_id
	_tech_script = null
	_apply_theme(theme_id, true)
	if persist and SaveManager:
		SaveManager.data["active_theme"] = theme_id
		SaveManager.hydrate_theme_progress(theme_id)
		SaveManager.save_game()
	theme_changed.emit(theme_id)
	return true


func _apply_theme(theme_id: String, _reload: bool) -> void:
	_active_id = theme_id
	_tech_script = _CyberpunkTech if theme_id == THEME_CYBERPUNK else _RyokanTech
	if Locale and Locale.has_method("apply_theme_overlay"):
		Locale.call_deferred("apply_theme_overlay", get_locale_overlay())


func get_display_name() -> String:
	return Locale.t("THEME_%s" % _active_id.to_upper()) if Locale else _active_id


# ── path resolvers ──

func get_decor_dir() -> String:
	if _active_id == THEME_CYBERPUNK:
		return "res://assets/resources/decor/"
	return "res://themes/japanese_ryokan/resources/decor/"


func get_decor_sprite_dir() -> String:
	if _active_id == THEME_CYBERPUNK:
		return "res://assets/sprites/decor/"
	return "res://themes/japanese_ryokan/sprites/decor/"


func get_decor_index_ids() -> Array:
	if _active_id == THEME_CYBERPUNK:
		return _CyberpunkDecorIndex.IDS
	return _RyokanDecorIndex.IDS


func get_decor_categories() -> Array[String]:
	if _active_id == THEME_JAPANESE_RYOKAN:
		return ["wallpaper", "floor", "furniture", "lantern", "decor", "audio", "pet"]
	return ["wallpaper", "floor", "furniture", "neon", "decor", "audio", "pet"]


func get_background_scene() -> PackedScene:
	return _CyberpunkBg if _active_id == THEME_CYBERPUNK else _RyokanBg


func get_particle_profile_id() -> String:
	return "neon_rain" if _active_id == THEME_CYBERPUNK else "sakura_rain"


func get_snapshot_filename() -> String:
	return "my_neon_rain_cafe.png" if _active_id == THEME_CYBERPUNK else "my_serenity_ryokan.png"


func get_invite_reward_decor() -> String:
	return "neon_heart" if _active_id == THEME_CYBERPUNK else "lantern_welcome"


func get_starter_decor_ids() -> PackedStringArray:
	if _active_id == THEME_CYBERPUNK:
		return PackedStringArray(["wp_neon_pink", "fl_checker", "cnt_classic", "neon_open"])
	return PackedStringArray(["wp_washi_cream", "fl_tatami", "cnt_wooden", "lantern_welcome"])


func get_starter_menu_ids() -> PackedStringArray:
	if _active_id == THEME_CYBERPUNK:
		return PackedStringArray(["latte", "americano", "tea"])
	return PackedStringArray(["usucha"])


func get_default_wallpaper() -> String:
	return "wp_neon_pink" if _active_id == THEME_CYBERPUNK else "wp_washi_cream"


func get_default_floor() -> String:
	return "fl_checker" if _active_id == THEME_CYBERPUNK else "fl_tatami"


# ── tech tree delegation ──

func get_tech_branches() -> Dictionary:
	return _tech_script.BRANCHES


func get_tech_nodes() -> Dictionary:
	return _tech_script.NODES


func get_tier_cost() -> Dictionary:
	return _tech_script.TIER_COST


func get_track_paths() -> Dictionary:
	return _tech_script.TRACK_PATHS


func get_track_path(track_id: String) -> String:
	return str(get_track_paths().get(track_id, ""))


func get_albums() -> Array:
	if _active_id == THEME_CYBERPUNK:
		return [
			{"name": "Vol.1 · Daytime", "tracks": [
				"track_01", "track_02", "track_03", "track_04", "track_05", "track_06",
				"track_07", "track_08", "track_09", "track_10", "track_11", "track_12",
			]},
			{"name": "Vol.2 · Midnight", "tracks": [
				"track_13", "track_14", "track_15", "track_16", "track_17", "track_18",
				"track_19", "track_20", "track_21", "track_22", "track_23", "track_24",
			]},
		]
	return [
		{"name": "Vol.1 · Morning Garden", "tracks": [
			"track_01", "track_02", "track_03", "track_04", "track_05", "track_06",
			"track_07", "track_08", "track_09", "track_10", "track_11", "track_12",
		]},
		{"name": "Vol.2 · Evening Onsen", "tracks": [
			"track_13", "track_14", "track_15", "track_16", "track_17", "track_18",
			"track_19", "track_20", "track_21", "track_22", "track_23", "track_24",
		]},
	]


func get_visualizer_hue_base() -> float:
	return 0.78 if _active_id == THEME_CYBERPUNK else 0.94


func get_menu_items() -> Dictionary:
	if _active_id == THEME_CYBERPUNK:
		return {
			"americano": {"price": 8, "brew_time": 2.0},
			"latte": {"price": 12, "brew_time": 3.0},
			"tea": {"price": 7, "brew_time": 2.5},
			"mocha": {"price": 14, "brew_time": 4.0},
			"matcha": {"price": 13, "brew_time": 3.0},
			"cocoa": {"price": 11, "brew_time": 3.0},
			"cake": {"price": 10, "brew_time": 2.5},
			"coldbrew": {"price": 15, "brew_time": 3.5},
			"special_blend": {"price": 18, "brew_time": 3.5},
			"galaxy_latte": {"price": 22, "brew_time": 4.0},
			"neon_float": {"price": 20, "brew_time": 4.5},
			"signature": {"price": 28, "brew_time": 5.0},
		}
	return {
		"usucha": {"price": 8, "brew_time": 2.5},
		"matcha_latte": {"price": 12, "brew_time": 3.0},
		"koicha": {"price": 16, "brew_time": 4.0},
		"hojicha_latte": {"price": 11, "brew_time": 3.0},
		"genmaicha": {"price": 9, "brew_time": 2.5},
		"matcha_affogato": {"price": 18, "brew_time": 3.5},
		"signature_matcha": {"price": 26, "brew_time": 5.0},
		"yuzu_tea": {"price": 10, "brew_time": 2.5},
		"amazake": {"price": 12, "brew_time": 3.0},
		"warabi_mochi": {"price": 14, "brew_time": 3.5},
		"omotenashi_set": {"price": 24, "brew_time": 4.5},
		# premium DLC menus (unlock via pack, not tech tree)
		"sakura_latte": {"price": 15, "brew_time": 3.0},
		"hanami_dango": {"price": 12, "brew_time": 2.5},
		"sakura_mochi": {"price": 13, "brew_time": 3.0},
		"hojicha_premium": {"price": 14, "brew_time": 3.0},
		"kuri_manju": {"price": 11, "brew_time": 2.5},
		"wagashi_set": {"price": 16, "brew_time": 3.5},
		"yuzu_onsen_tea": {"price": 13, "brew_time": 3.0},
		"onsen_manju": {"price": 12, "brew_time": 2.5},
		"ceremonial_koicha": {"price": 20, "brew_time": 4.5},
		"wagashi_nerikiri": {"price": 18, "brew_time": 4.0},
		"oshiruko": {"price": 14, "brew_time": 3.0},
		"yudofu": {"price": 16, "brew_time": 3.5},
		"shirokoicha": {"price": 22, "brew_time": 4.5},
	}


func get_premium_packs() -> Dictionary:
	if _active_id == THEME_CYBERPUNK:
		return _CYBERPUNK_PREMIUM_PACKS
	return _RYOKAN_PREMIUM_PACKS


const _CYBERPUNK_PREMIUM_PACKS := {
	"cyberpunk": {
		"name": "네온 사이버펑크 팩",
		"price_label": "$3.99",
		"tier": "PREMIUM",
		"tagline": "풀 네온 사이버펑크 — 벽지부터 아케이드까지 15종",
		"items": [
			"wp_cyberpunk", "fl_neongrid", "neon_lofiharu", "turntable_gold", "bird_neon",
			"cyber_skyline", "cyber_dragon", "cyber_holopalm", "cyber_stool", "cyber_arcade",
			"cyber_clock", "cyber_globe", "cyber_synth", "cyber_drone", "cyber_katana",
		],
	},
	"midnight": {
		"name": "미드나잇 카페 팩",
		"price_label": "$2.99",
		"tier": "STANDARD",
		"tagline": "포근한 한밤 무드 — 램프·달빛·캔들 9종",
		"items": [
			"wp_midnight", "fl_warmwood", "neon_rain", "lp_shelf",
			"mid_lamp", "mid_moonwin", "mid_candletrio", "mid_stargarland", "mid_armchair",
		],
	},
	"pets": {
		"name": "코지 펫 팩",
		"price_label": "$4.99",
		"tier": "DELUXE",
		"tagline": "고양이 5 + 강아지 6 + 캣타워·강아지집·밥그릇 14종",
		"items": [
			"cat_orange", "cat_black", "cat_calico", "cat_gray", "cat_siamese",
			"dog_white_terrier", "dog_yorkshire", "dog_corgi", "dog_shiba", "dog_husky", "dog_pug",
			"cat_tower", "dog_house", "pet_bowl",
		],
	},
}

const _RYOKAN_PREMIUM_PACKS := {
	"sakura_spring": {
		"name": "桜の春パック",
		"price_label": "$2.99",
		"tier": "STANDARD",
		"tagline": "桜満開 — 壁紙から花見シートまで10種",
		"items": [
			"wp_sakura_pink", "fl_petal_path", "lantern_sakura", "decor_sakura_tree",
			"decor_hanami_mat", "decor_sakura_fan", "furniture_sakura_table", "pet_sakura_cat",
			"audio_sakura_bells", "decor_petal_jar",
		],
		"menus": ["sakura_latte", "hanami_dango", "sakura_mochi"],
	},
	"momiji_autumn": {
		"name": "紅葉の秋パック",
		"price_label": "$2.99",
		"tier": "STANDARD",
		"tagline": "紅葉とこたつ — 秋の旅館10種",
		"items": [
			"wp_momiji", "fl_maple_leaves", "lantern_aki", "decor_maple_tree",
			"decor_kuri_basket", "decor_tsukimi_rabbit", "furniture_kotatsu", "pet_tanuki",
			"audio_autumn_koto", "decor_momiji_fan",
		],
		"menus": ["hojicha_premium", "kuri_manju", "wagashi_set"],
	},
	"onsen_twilight": {
		"name": "湯けむりの夕パック",
		"price_label": "$3.99",
		"tier": "PREMIUM",
		"tagline": "夕暮れ温泉 — 檜風呂と湯気11種",
		"items": [
			"wp_steam_blue", "fl_wet_stone", "lantern_onsen", "decor_yukata_rack",
			"decor_steam_pot", "decor_yuzu_basket", "furniture_onsen_tub", "pet_crane",
			"audio_waterfall", "decor_twilight_moon", "decor_sento_sign",
		],
		"menus": ["yuzu_onsen_tea", "onsen_manju", "amazake"],
	},
	"tea_ceremony": {
		"name": "茶道の間パック",
		"price_label": "$3.99",
		"tier": "PREMIUM",
		"tagline": "茶室の間 — 床の間から茶道具12種",
		"items": [
			"wp_tea_room", "fl_tatami_dark", "lantern_cha", "decor_chasen_set",
			"decor_chashaku", "decor_flower_ikebana", "furniture_tokonoma", "decor_wagashi_tier",
			"decor_tea_scroll", "audio_tea_bell", "pet_tea_cat", "decor_matcha_stone",
		],
		"menus": ["ceremonial_koicha", "koicha", "wagashi_nerikiri"],
	},
	"snow_garden": {
		"name": "雪庭の静寂パック",
		"price_label": "$4.99",
		"tier": "DELUXE",
		"tagline": "雪景色 — 冬の旅館12種",
		"items": [
			"wp_snow_white", "fl_snow_garden", "lantern_yuki", "decor_snowman",
			"decor_ice_lantern", "decor_camellia", "furniture_kotatsu_winter", "pet_snow_rabbit",
			"audio_wind_snow", "decor_frost_pine", "decor_hot_pot", "decor_oshiruko_set",
		],
		"menus": ["oshiruko", "yudofu", "shirokoicha"],
	},
}


# ── YouTube (PureFlow.Aesthetic for ryokan, NeonRainRefuge for cyberpunk) ──

func get_channel_url() -> String:
	return YT_NEON_CHANNEL if _active_id == THEME_CYBERPUNK else YT_PUREFLOW_CHANNEL


func get_8h_mix_url() -> String:
	var vid := str(get_youtube_8h_video_id())
	if vid.is_empty() or vid.begins_with("PLACEHOLDER"):
		return get_channel_url() + "/videos"
	return "https://www.youtube.com/watch?v=%s" % vid


func get_live_url() -> String:
	return get_channel_url() + "/live"


func get_subscribe_url() -> String:
	return get_channel_url() + "?sub_confirmation=1"


func get_youtube_8h_video_id() -> String:
	if _active_id == THEME_CYBERPUNK:
		return str(ProjectSettings.get_setting("serenity/youtube/cyberpunk_8h_video_id", "PLACEHOLDER_CYBERPUNK_8H"))
	return str(ProjectSettings.get_setting("serenity/youtube/ryokan_8h_video_id", "PLACEHOLDER_RYOKAN_8H"))


func get_locale_overlay() -> Dictionary:
	if _active_id == THEME_CYBERPUNK:
		return {}
	return {
		"SNAPSHOT_CAPTION": {
			"en": "I opened my ryokan at PureFlow.Aesthetic 🌸 Which seat is yours?\n🎮 https://lofiharu.itch.io/serenity-ryokan-garden\n🎵 @PureFlowAesthetic",
			"ko": "PureFlow.Aesthetic에서 내 료칸을 열었어요 🌸 당신의 자리는?\n🎮 https://lofiharu.itch.io/serenity-ryokan-garden\n🎵 @PureFlowAesthetic",
			"ja": "PureFlow.Aestheticで旅館を開きました 🌸 あなたの席は?\n🎮 https://lofiharu.itch.io/serenity-ryokan-garden\n🎵 @PureFlowAesthetic",
		},
		"BRANCH_matcha":     {"en": "Matcha Road", "ko": "말차의 길", "ja": "抹茶の道"},
		"BRANCH_garden":     {"en": "Garden & Seasons", "ko": "정원과 사계", "ja": "庭園と四季"},
		"BRANCH_tatami":     {"en": "Tatami Room", "ko": "다다미 방", "ja": "畳の間"},
		"BRANCH_onsen":      {"en": "Onsen & Bath", "ko": "온천과 목욕", "ja": "温泉と湯"},
		"BRANCH_omotenashi": {"en": "Omotenashi", "ko": "오모테나시", "ja": "おもてなし"},
	}


func default_theme_blob(theme_id: String) -> Dictionary:
	var wp := "wp_neon_pink" if theme_id == THEME_CYBERPUNK else "wp_washi_cream"
	var fl := "fl_checker" if theme_id == THEME_CYBERPUNK else "fl_tatami"
	var menus := ["latte", "americano", "tea"] if theme_id == THEME_CYBERPUNK else ["usucha"]
	return {
		"playlist_index": 0,
		"album_index": 0,
		"total_served": 0,
		"total_earnings": 0,
		"coins_spent": 0,
		"cafe_level": 1,
		"owned_decor": [],
		"seen_decor": [],
		"seen_decor_init": false,
		"placed_decor": {},
		"flipped_decor": {},
		"active_wallpaper": wp,
		"active_floor": fl,
		"unlocked_menu": menus,
		"unlocked_nodes": [],
		"unlocked_ingredients": [],
		"unlocked_tracks": [],
		"reward_unlocked_decor": [],
		"redeemed_codes": [],
		"first_regular_done": false,
	}
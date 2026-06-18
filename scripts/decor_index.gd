extends Node
## 데코 리소스 인덱스 (자동 생성) — export 빌드에서 DirAccess 스캔이 .remap 때문에 실패하는 걸
## 우회하기 위한 명시적 목록. 새 데코 추가 시 tools/gen_decor_index.py 재실행.

const IDS: Array[String] = [
	"bean_sacks", "bird_neon", "blender", "books_stack", "bookshelf", "booth_neon",
	"cake_stand", "candle_set", "cat_black", "cat_calico", "cat_gray", "cat_orange",
	"cat_siamese", "cat_tower", "cat_window", "chair_soft", "chalkboard_menu", "cnt_classic",
	"coffee_grinder", "coffee_table", "cyber_arcade", "cyber_clock", "cyber_dragon", "cyber_drone",
	"cyber_globe", "cyber_holopalm", "cyber_katana", "cyber_skyline", "cyber_stool", "cyber_synth",
	"dog_corgi", "dog_house", "dog_husky", "dog_pug", "dog_shiba", "dog_sleepy",
	"dog_white_terrier", "dog_yorkshire", "espresso_machine", "fairy_lights", "fl_checker", "fl_neongrid",
	"fl_warmwood", "floor_lamp", "jukebox", "lp_shelf", "mid_armchair", "mid_candletrio",
	"mid_lamp", "mid_moonwin", "mid_stargarland", "mug_rack", "neon_arrow", "neon_coffee",
	"neon_coffee_sign", "neon_drink", "neon_heart", "neon_lofiharu", "neon_music", "neon_open",
	"neon_rain", "neon_ramen", "pastry_case", "pet_bowl", "plant_bonsai", "plant_cactus",
	"plant_flower", "plant_hanging", "plant_monstera", "plant_palm", "plant_succulent", "poster_album",
	"pour_over", "rug_cozy", "sofa_corner", "speaker_pair", "stool_bar", "tbl_round",
	"tea_set", "turntable_gold", "wall_clock", "water_dispenser", "wp_cyberpunk", "wp_midnight",
	"wp_neon_pink", "wp_woodtone",
]

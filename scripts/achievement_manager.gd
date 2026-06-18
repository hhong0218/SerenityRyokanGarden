extends Node

const DEFINITIONS: Array[Dictionary] = [
	{"id": "first_serve", "name": "첫 한 잔", "reward": 10, "check": "_check_first_serve"},
	{"id": "serve_100", "name": "100잔 달성", "reward": 50, "check": "_check_serve_100"},
	{"id": "serve_500", "name": "500잔 달성", "reward": 120, "check": "_check_serve_500"},
	{"id": "first_decor", "name": "첫 꾸미기", "reward": 15, "check": "_check_first_decor"},
	{"id": "decorator_pro", "name": "데코 장인 (10개 배치)", "reward": 45, "check": "_check_decorator_pro"},
	{"id": "neon_trio", "name": "네온 3종", "reward": 30, "check": "_check_neon_trio"},
	{"id": "neon_master", "name": "네온 마스터 (5종)", "reward": 70, "check": "_check_neon_master"},
	{"id": "level_5", "name": "Lv.5 카페", "reward": 40, "check": "_check_level_5"},
	{"id": "level_10", "name": "Lv.10 카페", "reward": 100, "check": "_check_level_10"},
	{"id": "collection_half", "name": "도감 50%", "reward": 60, "check": "_check_collection_half"},
	{"id": "collection_full", "name": "도감 100% 완성", "reward": 150, "check": "_check_collection_full"},
	{"id": "drink_master", "name": "음료 마스터 (8종 해금)", "reward": 80, "check": "_check_drink_master"},
	{"id": "first_regular", "name": "첫 단골", "reward": 20, "check": "_check_first_regular"},
	{"id": "tip_lover", "name": "팁 마니아", "reward": 25, "check": "_check_tip_lover"},
	{"id": "big_spender", "name": "큰손 (500💰 소비)", "reward": 50, "check": "_check_big_spender"},
	{"id": "invite_friend", "name": "친구 초대", "reward": 0, "check": "_check_invite_friend"},
	{"id": "yt_supporter", "name": "LoFiHaru 응원", "reward": 20, "check": "_check_yt_supporter"},
]

var _tip_count := 0


func _ready() -> void:
	SaveManager.level_changed.connect(_on_progress)
	if SaveManager.has_signal("coins_changed"):
		pass


func record_tip() -> void:
	_tip_count += 1
	_evaluate_all()


func record_regular() -> void:
	SaveManager.data["first_regular_done"] = true
	SaveManager.save_game()
	_evaluate_all()


func _on_progress(_lvl: int = 0) -> void:
	_evaluate_all()


func evaluate() -> void:
	_evaluate_all()


func _evaluate_all() -> void:
	for def in DEFINITIONS:
		if SaveManager.has_achievement(def["id"]):
			continue
		if call(def["check"]):
			SaveManager.unlock_achievement(def["id"], def["reward"])


func _check_first_serve() -> bool:
	return int(SaveManager.data.get("total_served", 0)) >= 1


func _check_serve_100() -> bool:
	return int(SaveManager.data.get("total_served", 0)) >= 100


func _check_first_decor() -> bool:
	# 실제 데코 배치 기준만(메뉴 해금으로 coins_spent 올라도 오발동 안 하게)
	return SaveManager.get_placed_decor().size() > 0


func _check_neon_trio() -> bool:
	# 무료(테크트리) 네온만으로 달성 가능하게 — 프리미엄/초대 전용 제외
	var neon_owned := 0
	for id in ["neon_open", "neon_coffee", "neon_heart", "neon_arrow"]:
		if SaveManager.owns_decor(id):
			neon_owned += 1
	return neon_owned >= 3


func _check_level_5() -> bool:
	return SaveManager.get_cafe_level() >= 5


func _check_collection_half() -> bool:
	return SaveManager.get_collection_percent() >= 50.0


func _check_first_regular() -> bool:
	return bool(SaveManager.data.get("first_regular_done", false))


func _check_tip_lover() -> bool:
	return _tip_count >= 5


func _check_serve_500() -> bool:
	return int(SaveManager.data.get("total_served", 0)) >= 500


func _check_decorator_pro() -> bool:
	return SaveManager.get_placed_decor().size() >= 10


func _check_neon_master() -> bool:
	# 무료 네온 4종 전부 소유 — 프리미엄(neon_rain)·초대(neon_lofiharu) 의존 제거
	var n := 0
	for id in ["neon_open", "neon_coffee", "neon_heart", "neon_arrow"]:
		if SaveManager.owns_decor(id):
			n += 1
	return n >= 4


func _check_level_10() -> bool:
	return SaveManager.get_cafe_level() >= 10


func _check_collection_full() -> bool:
	return SaveManager.get_collection_percent() >= 100.0


func _check_drink_master() -> bool:
	return int(SaveManager.data.get("unlocked_menu", []).size()) >= 8


func _check_big_spender() -> bool:
	return int(SaveManager.data.get("coins_spent", 0)) >= 500


func _check_invite_friend() -> bool:
	return SaveManager.is_invited()


func _check_yt_supporter() -> bool:
	return int(SaveManager.data.get("yt_clicks", 0)) >= 1


func get_definitions() -> Array:
	return DEFINITIONS
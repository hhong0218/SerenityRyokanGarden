extends Node

var DECOR_DIR: String:
	get: return ThemeManager.get_decor_dir()

var CATEGORIES: Array[String]:
	get: return ThemeManager.get_decor_categories()

var PREMIUM_PACKS: Dictionary:
	get: return ThemeManager.get_premium_packs()

var items: Dictionary = {}
var by_category: Dictionary = {}


func _ready() -> void:
	ThemeManager.theme_changed.connect(_on_theme_changed)
	_load_catalog()


func reload_catalog() -> void:
	_load_catalog()


func _on_theme_changed(_tid: String) -> void:
	_load_catalog()


func _load_catalog() -> void:
	items.clear()
	for cat in CATEGORIES:
		by_category[cat] = []

	# 1) 테마별 명시적 인덱스로 로드 — export 빌드 안전
	for id in ThemeManager.get_decor_index_ids():
		if items.has(id):
			continue
		var res: Resource = load(DECOR_DIR + id + ".tres")
		if _is_decor_item(res):
			_register_item(res)

	# 2) (에디터 전용 보조) 인덱스에 없는 새 .tres 도 자동 인식 — 개발 편의
	if OS.has_feature("editor"):
		var dir := DirAccess.open(DECOR_DIR)
		if dir:
			dir.list_dir_begin()
			var file_name := dir.get_next()
			while file_name != "":
				if not dir.current_is_dir() and file_name.ends_with(".tres"):
					var id := file_name.trim_suffix(".tres")
					if not items.has(id):
						var res: Resource = load(DECOR_DIR + file_name)
						if _is_decor_item(res):
							_register_item(res)
				file_name = dir.get_next()
			dir.list_dir_end()


func _is_decor_item(res: Resource) -> bool:
	return res != null and res.has_method("is_global")


func _register_item(item: Resource) -> void:
	items[item.id] = item
	if not by_category.has(item.category):
		by_category[item.category] = []
	by_category[item.category].append(item)


func get_item(item_id: String) -> Resource:
	return items.get(item_id, null)


func get_category_items(category: String) -> Array:
	return by_category.get(category, [])


func get_all_items() -> Array:
	return items.values()


func get_premium_pack(pack_id: String) -> Dictionary:
	return PREMIUM_PACKS.get(pack_id, {})
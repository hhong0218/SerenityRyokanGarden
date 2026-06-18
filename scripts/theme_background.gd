extends Node2D
## Swaps active theme background scene (cyberpunk rain / ryokan sakura).

var _active_bg: Node2D = null


func _ready() -> void:
	add_to_group("cafe_background")
	ThemeManager.theme_changed.connect(_on_theme_changed)
	_swap_background(ThemeManager.get_active_id())


func _on_theme_changed(_theme_id: String) -> void:
	_swap_background(ThemeManager.get_active_id())


func _swap_background(_theme_id: String) -> void:
	if _active_bg:
		_active_bg.queue_free()
		_active_bg = null
	var scene: PackedScene = ThemeManager.get_background_scene()
	if scene == null:
		return
	_active_bg = scene.instantiate()
	add_child(_active_bg)


func apply_surfaces() -> void:
	if _active_bg and _active_bg.has_method("apply_surfaces"):
		_active_bg.apply_surfaces()


func set_time_of_day(hour: int) -> void:
	if _active_bg and _active_bg.has_method("set_time_of_day"):
		_active_bg.set_time_of_day(hour)
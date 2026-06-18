extends Resource
class_name DecorResource

@export var id: String = ""
@export var display_name: String = ""
@export var category: String = ""
@export var price: int = 0
@export var texture: Texture2D = null
@export var grid_size: Vector2i = Vector2i(1, 1)
@export var level_req: int = 1
@export var is_premium: bool = false
@export var texture_hint: String = ""
@export var premium_pack: String = ""
@export var reward_ad_unlock: bool = false


func is_global() -> bool:
	return category in ["wallpaper", "floor"]
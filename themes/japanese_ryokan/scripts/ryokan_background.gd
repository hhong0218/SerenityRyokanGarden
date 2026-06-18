extends Node2D
## Japanese ryokan interior — sakura petal shader on shoji windows.
## UV: themes/japanese_ryokan/data/sakura_uv.gd · recalibrate via tools/diag_sakura.gd

const _UvData := preload("res://themes/japanese_ryokan/data/sakura_uv.gd")

const BG_PATH := "res://themes/japanese_ryokan/sprites/ryokan_bg.png"
const SAKURA_TEX_PATH := "res://themes/japanese_ryokan/sprites/sakura_petals_tile.png"
const VIEW := Vector2(1280, 720)

const WALL_TINTS := {
	"wp_washi_cream": Color(1.06, 1.01, 0.94),
	"wp_indigo":      Color(0.84, 0.89, 1.04),
	"wp_moss":        Color(0.96, 1.04, 0.93),
}
const FLOOR_TINTS := {
	"fl_tatami":      Color(1.04, 0.99, 0.89),
	"fl_stone_path":  Color(0.99, 0.98, 1.0),
}

const SAKURA_SHADER := """
shader_type canvas_item;
render_mode blend_add;
uniform float fall_speed = 0.028;
uniform float sway = 0.006;
uniform float strength = 0.38;
uniform vec3 petal_tint = vec3(1.08, 0.86, 0.93);
uniform float feather_x = 0.014;
uniform float feather_y = 0.018;
uniform vec4 win1 = vec4(0.118, 0.083, 0.289, 0.611);
uniform vec4 win2 = vec4(0.414, 0.083, 0.586, 0.611);
uniform vec4 win3 = vec4(0.711, 0.083, 0.852, 0.611);
float panel_mask(vec2 p, vec4 r) {
	float mx = smoothstep(r.x - feather_x, r.x + feather_x, p.x)
		* (1.0 - smoothstep(r.z - feather_x, r.z + feather_x, p.x));
	float my = smoothstep(r.y - feather_y, r.y + feather_y, p.y)
		* (1.0 - smoothstep(r.w - feather_y, r.w + feather_y, p.y));
	return mx * my;
}
void fragment() {
	vec2 uv = UV;
	uv.y -= TIME * fall_speed;
	uv.x += sin(TIME * 0.55 + UV.y * 9.0) * sway;
	vec4 petal = texture(TEXTURE, uv);
	float m = max(panel_mask(UV, win1), max(panel_mask(UV, win2), panel_mask(UV, win3)));
	float a = strength * petal.a * m * smoothstep(0.0, 0.08, m);
	COLOR = vec4(petal.rgb * petal_tint, a);
}
"""

@onready var room_backdrop: ColorRect = $RoomBackdrop
@onready var backdrop: Sprite2D = $Backdrop
@onready var sakura_particles: CPUParticles2D = $SakuraParticles
@onready var mist: CPUParticles2D = $MistParticles

var _surface_tint := Color.WHITE
var _time_tint := Color(1.02, 0.98, 0.94)
var _sakura_overlay: Sprite2D = null
var _shader_mat: ShaderMaterial = null


func _ready() -> void:
	add_to_group("cafe_background")
	_setup_backdrop()
	_setup_sakura_shader()
	_apply_pureflow_particles()
	apply_surfaces()
	if sakura_particles:
		sakura_particles.emitting = true


func _setup_backdrop() -> void:
	var tex: Texture2D = _load_png(BG_PATH)
	if tex and backdrop:
		backdrop.texture = tex
		backdrop.position = VIEW * 0.5
		var ts := tex.get_size()
		if ts.x > 0 and ts.y > 0:
			backdrop.scale = Vector2(VIEW.x / ts.x, VIEW.y / ts.y)
	elif room_backdrop:
		room_backdrop.color = Color(0.14, 0.11, 0.09, 1)


func _load_png(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		if t:
			return t
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img:
			return ImageTexture.create_from_image(img)
	return null


func _setup_sakura_shader() -> void:
	var gtex: Texture2D = _load_png(SAKURA_TEX_PATH)
	if gtex == null:
		return
	_sakura_overlay = Sprite2D.new()
	_sakura_overlay.name = "SakuraShaderOverlay"
	_sakura_overlay.texture = gtex
	_sakura_overlay.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_sakura_overlay.position = VIEW * 0.5
	var gs := gtex.get_size()
	if gs.x > 0 and gs.y > 0:
		_sakura_overlay.scale = Vector2(VIEW.x / gs.x, VIEW.y / gs.y)
	_sakura_overlay.z_index = 6
	var sh := Shader.new()
	sh.code = SAKURA_SHADER
	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = sh
	_apply_shader_uniforms(_is_daytime())
	_sakura_overlay.material = _shader_mat
	add_child(_sakura_overlay)


func _apply_shader_uniforms(day: bool) -> void:
	if _shader_mat == null:
		return
	var cfg: Dictionary = _UvData.SHADER
	var wins: Array = _UvData.SHOJI_WINS
	_shader_mat.set_shader_parameter("fall_speed", cfg.get("fall_speed", 0.028))
	_shader_mat.set_shader_parameter("sway", cfg.get("sway", 0.006))
	_shader_mat.set_shader_parameter("strength", cfg.get("strength_day", 0.38) if day else cfg.get("strength_night", 0.22))
	var tint: Vector3 = cfg.get("tint_rgb", Vector3(1.08, 0.86, 0.93))
	_shader_mat.set_shader_parameter("petal_tint", tint)
	_shader_mat.set_shader_parameter("feather_x", cfg.get("feather_x", 0.014))
	_shader_mat.set_shader_parameter("feather_y", cfg.get("feather_y", 0.018))
	if wins.size() > 0:
		_shader_mat.set_shader_parameter("win1", wins[0])
	if wins.size() > 1:
		_shader_mat.set_shader_parameter("win2", wins[1])
	if wins.size() > 2:
		_shader_mat.set_shader_parameter("win3", wins[2])


func _apply_pureflow_particles() -> void:
	# Gentle drift — PureFlow morning garden, not storm
	if sakura_particles:
		sakura_particles.amount = 72
		sakura_particles.lifetime = 10.0
		sakura_particles.direction = Vector2(0.03, 1)
		sakura_particles.spread = 14.0
		sakura_particles.gravity = Vector2(5, 28)
		sakura_particles.initial_velocity_min = 14.0
		sakura_particles.initial_velocity_max = 38.0
		sakura_particles.scale_amount_min = 0.35
		sakura_particles.scale_amount_max = 0.95
		sakura_particles.color = Color(1.0, 0.78, 0.86, 0.32)
	if mist:
		mist.amount = 18
		mist.color = Color(0.96, 0.92, 0.98, 0.03)


func _is_daytime() -> bool:
	return _time_tint.b > 0.9


func apply_surfaces() -> void:
	var wp := SaveManager.get_active_surface("wallpaper")
	var fl := SaveManager.get_active_surface("floor")
	var wt: Color = WALL_TINTS.get(wp, Color.WHITE)
	var ft: Color = FLOOR_TINTS.get(fl, Color.WHITE)
	_surface_tint = Color(wt.r * ft.r, wt.g * ft.g, wt.b * ft.b, 1.0)
	_apply_tint()


func set_time_of_day(hour: int) -> void:
	if hour >= 6 and hour < 18:
		_time_tint = Color(1.02, 0.98, 0.94)
	else:
		_time_tint = Color(0.90, 0.84, 0.96)
	_apply_tint()


func _apply_tint() -> void:
	var c := _surface_tint * _time_tint
	if backdrop:
		backdrop.modulate = c
	if _sakura_overlay:
		_sakura_overlay.modulate.a = 0.50 if _is_daytime() else 0.28
	_apply_shader_uniforms(_is_daytime())


## diag_sakura.gd / F5 debug — current window rects
func get_shoji_wins() -> Array:
	return _UvData.SHOJI_WINS.duplicate()
extends Node2D
## AI 생성 카페 배경 이미지 + 비/안개 파티클 오버레이.

const BG_PATH := "res://assets/sprites/cafe_bg.png"
const VIEW := Vector2(1280, 720)

# 배경이 단일 baked 씬이라 벽/바닥을 따로 교체할 수 없어, 선택한 벽지/바닥으로
# 카페 전체 무드를 틴트(recolor)해 변경이 눈에 보이게 한다.
const WALL_TINTS := {
	"wp_neon_pink": Color(1.10, 0.90, 1.02),
	"wp_woodtone":  Color(1.10, 1.00, 0.86),
	"wp_midnight":  Color(0.80, 0.88, 1.12),
	"wp_cyberpunk": Color(1.06, 0.86, 1.10),
}
const FLOOR_TINTS := {
	"fl_checker":  Color(1.04, 1.00, 1.02),
	"fl_warmwood": Color(1.08, 1.00, 0.90),
	"fl_neongrid": Color(0.90, 1.02, 1.10),
}

const RAIN_GLASS_PATH := "res://assets/sprites/rain_glass.png"

@onready var backdrop: Sprite2D = $Backdrop
@onready var rain: CPUParticles2D = $Rain
@onready var mist: CPUParticles2D = $MistParticles
@onready var neon_dust: CPUParticles2D = $NeonDust

var _surface_tint := Color.WHITE
var _time_tint := Color(1.05, 1.0, 0.94)
var _rain_glass: Sprite2D = null
var _glass_t := 0.0


func _ready() -> void:
	add_to_group("cafe_background")
	var tex: Texture2D = load(BG_PATH)
	if tex and backdrop:
		backdrop.texture = tex
		backdrop.position = VIEW * 0.5
		var ts := tex.get_size()
		if ts.x > 0 and ts.y > 0:
			backdrop.scale = Vector2(VIEW.x / ts.x, VIEW.y / ts.y)
	# 전체화면 입자 비(rain, z=10)는 마스킹이 없어 선반/벽/바닥까지 쏟아진다 → "유리에만" 의도와 충돌.
	# 비는 _rain_glass 셰이더(배경 밝기로 유리만 마스킹)로만 그린다. 안개/네온더스트는 은은하므로 유지.
	if rain:
		rain.emitting = false
	for p in [mist, neon_dust]:
		if p:
			p.emitting = true
	_setup_rain_glass()
	apply_surfaces()


## 창가 빗물 — 셰이더로 텍스처를 아래로 흘려(애니메이션) + 창문 4칸(UV 사각형)에만 마스킹.
## 밝기 추정이 아니라 좌표로 가두어 기둥/벽/선반/바닥/천장에 비가 새지 않는다. 가산 블렌드.
## 창문 좌표는 cafe_bg.png 스캔으로 도출(tools/diag_rain.gd). 배경 아트가 바뀌면 win1~4 재조정.
const RAIN_SHADER := """
shader_type canvas_item;
render_mode blend_add;
uniform float speed = 0.06;
uniform float strength = 0.6;
uniform vec4 win1 = vec4(0.235, 0.104, 0.320, 0.455);
uniform vec4 win2 = vec4(0.334, 0.104, 0.513, 0.455);
uniform vec4 win3 = vec4(0.524, 0.104, 0.703, 0.455);
uniform vec4 win4 = vec4(0.715, 0.104, 0.810, 0.455);
float rmask(vec2 p, vec4 r) {
	float fx = 0.010;
	float fy = 0.014;
	float mx = smoothstep(r.x - fx, r.x + fx, p.x) * (1.0 - smoothstep(r.z - fx, r.z + fx, p.x));
	float my = smoothstep(r.y - fy, r.y + fy, p.y) * (1.0 - smoothstep(r.w - fy, r.w + fy, p.y));
	return mx * my;
}
void fragment() {
	vec2 uv = UV;
	uv.y -= TIME * speed;          // 빗물 텍스처가 아래로 흐름
	vec4 c = texture(TEXTURE, uv);
	float m = max(max(rmask(UV, win1), rmask(UV, win2)), max(rmask(UV, win3), rmask(UV, win4)));
	COLOR = vec4(c.rgb, strength * m);
}
"""


func _setup_rain_glass() -> void:
	var gtex: Texture2D = load(RAIN_GLASS_PATH)
	if gtex == null:
		return
	_rain_glass = Sprite2D.new()
	_rain_glass.texture = gtex
	_rain_glass.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED  # UV 스크롤 wrap
	_rain_glass.position = VIEW * 0.5
	var gs := gtex.get_size()
	if gs.x > 0 and gs.y > 0:
		_rain_glass.scale = Vector2(VIEW.x / gs.x, VIEW.y / gs.y)
	_rain_glass.z_index = 6
	var sh := Shader.new()
	sh.code = RAIN_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_rain_glass.material = mat  # 창문 좌표 마스크는 셰이더 uniform 기본값에 내장됨
	add_child(_rain_glass)


## 벽지/바닥 변경 → 카페 무드 틴트로 반영 (벽지 70% + 바닥 30% 블렌드)
func apply_surfaces() -> void:
	var wp: String = SaveManager.get_active_surface("wallpaper")
	var fl: String = SaveManager.get_active_surface("floor")
	var wt: Color = WALL_TINTS.get(wp, Color.WHITE)
	var ft: Color = FLOOR_TINTS.get(fl, Color.WHITE)
	_surface_tint = wt.lerp(ft, 0.3)
	_update_modulate()


func set_time_of_day(hour: int) -> void:
	# 비는 셰이더(_rain_glass)로 그려지고 rain 파티클은 emitting=false라
	# rain.amount 변경은 효과 없는 死코드였음 → 제거. 시간대는 틴트로만 반영.
	var night := hour < 6 or hour >= 18
	_time_tint = Color(0.86, 0.83, 1.0) if night else Color(1.05, 1.0, 0.94)
	_update_modulate()


func _update_modulate() -> void:
	if backdrop:
		backdrop.modulate = _surface_tint * _time_tint

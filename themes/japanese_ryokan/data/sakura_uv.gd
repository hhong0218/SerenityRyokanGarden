extends RefCounted
class_name SakuraUvData
## Shoji window UV rects + PureFlow.Aesthetic sakura tuning.
## Re-calibrate: godot --headless -s res://tools/diag_sakura.gd

# Normalized UV (x0, y0, x1, y1) — from ryokan_bg.png scan 2026-06-18
const SHOJI_WINS: Array[Vector4] = [
	Vector4(0.118, 0.083, 0.289, 0.611),  # left shoji
	Vector4(0.414, 0.083, 0.586, 0.611),  # center shoji
	Vector4(0.711, 0.083, 0.852, 0.611),  # right shoji
]

# PureFlow.Aesthetic — soft morning healing (not arcade/neon)
const SHADER := {
	"fall_speed": 0.028,
	"sway": 0.006,
	"strength_day": 0.38,
	"strength_night": 0.22,
	"tint_rgb": Vector3(1.08, 0.86, 0.93),
	"feather_x": 0.014,
	"feather_y": 0.018,
}
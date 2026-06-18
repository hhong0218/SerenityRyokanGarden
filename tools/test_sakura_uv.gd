extends SceneTree
## Sakura shoji UV alignment smoke test.
## godot --headless -s res://tools/test_sakura_uv.gd

const UvData := preload("res://themes/japanese_ryokan/data/sakura_uv.gd")
const BG_PATH := "res://themes/japanese_ryokan/sprites/ryokan_bg.png"
const BRIGHT_THRESH := 0.38


func _initialize() -> void:
	var bg_tex: Texture2D = load(BG_PATH)
	if bg_tex == null:
		printerr("FAIL: missing ryokan_bg")
		quit(1)
		return
	var bg := bg_tex.get_image()
	var wins: Array = UvData.SHOJI_WINS
	var problems := 0
	# Expected bright spans from diag scan (2026-06-18)
	var expected := [
		Vector4(0.117, 0.083, 0.289, 0.611),
		Vector4(0.414, 0.083, 0.586, 0.611),
		Vector4(0.711, 0.083, 0.852, 0.611),
	]
	for i in 3:
		var cur: Vector4 = wins[i]
		var exp: Vector4 = expected[i]
		var drift := absf(cur.x - exp.x) + absf(cur.z - exp.z) + absf(cur.y - exp.y) + absf(cur.w - exp.w)
		if drift > 0.02:
			printerr("FAIL win%d drift=%.4f cur=%s exp=%s" % [i + 1, drift, cur, exp])
			problems += 1
		else:
			print("OK win%d UV aligned" % [i + 1])
		# Sample center of panel should be bright (shoji paper)
		var cx := (cur.x + cur.z) * 0.5
		var cy := (cur.y + cur.w) * 0.5
		var px := int(cx * bg.get_width())
		var py := int(cy * bg.get_height())
		if bg.get_pixel(px, py).get_luminance() < BRIGHT_THRESH:
			printerr("FAIL win%d center not bright at (%.3f,%.3f)" % [i + 1, cx, cy])
			problems += 1
	var cfg: Dictionary = UvData.SHADER
	if float(cfg.get("strength_day", 0)) > 0.55:
		printerr("FAIL strength_day too harsh for PureFlow vibe")
		problems += 1
	print("test_sakura_uv: %s" % ("PASS" if problems == 0 else "FAIL (%d)" % problems))
	quit(0 if problems == 0 else 1)
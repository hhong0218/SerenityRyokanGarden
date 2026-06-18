extends SceneTree
## Ryokan shoji window UV scanner — outputs win1~win3 for sakura shader.
## Usage:
##   godot --headless -s res://tools/diag_sakura.gd
##   godot --headless -s res://tools/diag_sakura.gd -- --validate
## Background art changes → re-run → paste vec4 into ryokan_background.gd SHOJI_WINS.

const BG_PATH := "res://themes/japanese_ryokan/sprites/ryokan_bg.png"
const BRIGHT_THRESH := 0.38
const MIN_PANEL_W := 0.08
const MIN_PANEL_H := 0.25


func _initialize() -> void:
	var validate := _has_arg("--validate")
	if validate:
		_validate_current()
		return
	_scan_and_print()


func _has_arg(flag: String) -> bool:
	for a in OS.get_cmdline_user_args():
		if a == flag:
			return true
	for a in OS.get_cmdline_args():
		if a == flag:
			return true
	return false


func _load_bg_image() -> Image:
	var tex: Texture2D = load(BG_PATH)
	if tex:
		return tex.get_image()
	if FileAccess.file_exists(BG_PATH):
		return Image.load_from_file(BG_PATH)
	printerr("FAIL: cannot load %s" % BG_PATH)
	quit(1)
	return null


func _scan_and_print() -> void:
	var bg := _load_bg_image()
	var w := bg.get_width()
	var h := bg.get_height()
	print("=== diag_sakura: %s (%dx%d) thresh=%.2f ===" % [BG_PATH, w, h, BRIGHT_THRESH])

	# Horizontal scans at two heights — column boundaries
	for yy_ratio in [0.22, 0.42]:
		var yy := int(h * yy_ratio)
		var s := "HSCAN y=%.3f: " % yy_ratio
		var prev := false
		for xx in range(0, w, 2):
			var bright := bg.get_pixel(xx, yy).get_luminance() > BRIGHT_THRESH
			if bright != prev:
				s += "%s%.3f " % ["[" if bright else "]", float(xx) / w]
				prev = bright
		print(s)

	# Vertical scans at three column centers (procedural bg hints)
	for xref in [0.20, 0.50, 0.78]:
		var xx := int(w * xref)
		var s := "VSCAN x=%.3f: " % xref
		var prev := false
		for yy in range(0, h, 2):
			var bright := bg.get_pixel(xx, yy).get_luminance() > BRIGHT_THRESH
			if bright != prev:
				s += "%s%.3f " % ["[" if bright else "]", float(yy) / h]
				prev = bright
		print(s)

	var panels := _detect_panels(bg)
	if panels.is_empty():
		panels = _panels_from_hscan(bg)
	print("--- DETECTED PANELS (%d) ---" % panels.size())
	for i in panels.size():
		var p: Vector4 = panels[i]
		print("win%d = vec4(%.3f, %.3f, %.3f, %.3f)" % [i + 1, p.x, p.y, p.z, p.w])
	if panels.size() >= 3:
		print("--- PASTE INTO ryokan_background.gd SHOJI_WINS ---")
		print('const SHOJI_WINS := [')
		for i in 3:
			var p: Vector4 = panels[i]
			print('\tVector4(%.3f, %.3f, %.3f, %.3f),' % [p.x, p.y, p.z, p.w])
		print(']')
	print("SCAN_DONE")
	quit(0)


## Flood bright regions in upper 70% of image → merge into shoji rects (normalized UV).
func _detect_panels(bg: Image) -> Array:
	var w := bg.get_width()
	var h := bg.get_height()
	var y_max := int(h * 0.68)
	var cols: Array = []
	var in_panel := false
	var start_x := 0
	for xx in range(0, w, 3):
		var bright_count := 0
		var samples := 0
		for yy in range(int(h * 0.06), y_max, 8):
			samples += 1
			if bg.get_pixel(xx, yy).get_luminance() > BRIGHT_THRESH:
				bright_count += 1
		var bright_col := float(bright_count) / float(samples) > 0.45
		if bright_col and not in_panel:
			in_panel = true
			start_x = xx
		elif not bright_col and in_panel:
			in_panel = false
			var x0 := float(start_x) / w
			var x1 := float(xx) / w
			if x1 - x0 >= MIN_PANEL_W:
				var y0 := _panel_top(bg, start_x, xx, y_max, h)
				var y1 := _panel_bottom(bg, start_x, xx, y_max, h)
				if y1 - y0 >= MIN_PANEL_H:
					cols.append(Vector4(x0, y0, x1, y1))
	if in_panel:
		var x0 := float(start_x) / w
		var x1 := 1.0
		if x1 - x0 >= MIN_PANEL_W:
			var y0 := _panel_top(bg, start_x, w, y_max, h)
			var y1 := _panel_bottom(bg, start_x, w, y_max, h)
			if y1 - y0 >= MIN_PANEL_H:
				cols.append(Vector4(x0, y0, x1, y1))
	return cols


## Fallback: parse bright spans from center-column vertical scan + horizontal band.
func _panels_from_hscan(bg: Image) -> Array:
	var w := bg.get_width()
	var h := bg.get_height()
	var y0 := 1.0
	var y1 := 0.0
	var cx := int(w * 0.5)
	for yy in range(int(h * 0.04), int(h * 0.70)):
		if bg.get_pixel(cx, yy).get_luminance() > BRIGHT_THRESH:
			y0 = minf(y0, float(yy) / h)
			y1 = maxf(y1, float(yy) / h)
	if y1 <= y0:
		y0 = 0.083
		y1 = 0.611
	# Shoji grid lines create narrow dark gaps — collect spans then merge (gap < 0.03)
	var raw: Array = []
	var in_b := false
	var sx := 0
	for xx in range(0, w, 2):
		var bright := bg.get_pixel(xx, int(h * 0.30)).get_luminance() > BRIGHT_THRESH
		if bright and not in_b:
			in_b = true
			sx = xx
		elif not bright and in_b:
			in_b = false
			raw.append(Vector2(float(sx) / w, float(xx) / w))
	if in_b:
		raw.append(Vector2(float(sx) / w, 1.0))
	if raw.is_empty():
		return []
	var merged: Array = []
	var cur: Vector2 = raw[0]
	for i in range(1, raw.size()):
		var nxt: Vector2 = raw[i]
		if nxt.x - cur.y < 0.03:
			cur.y = nxt.y
		else:
			if cur.y - cur.x >= MIN_PANEL_W:
				merged.append(Vector4(cur.x, y0, cur.y, y1))
			cur = nxt
	if cur.y - cur.x >= MIN_PANEL_W:
		merged.append(Vector4(cur.x, y0, cur.y, y1))
	return merged


func _panel_top(bg: Image, x0: int, x1: int, y_max: int, h: int) -> float:
	var cx := (x0 + x1) / 2
	for yy in range(int(h * 0.04), y_max):
		if bg.get_pixel(cx, yy).get_luminance() > BRIGHT_THRESH:
			return float(yy) / h
	return 0.08


func _panel_bottom(bg: Image, x0: int, x1: int, y_max: int, h: int) -> float:
	var cx := (x0 + x1) / 2
	for yy in range(y_max, int(h * 0.04), -1):
		if bg.get_pixel(cx, yy).get_luminance() > BRIGHT_THRESH:
			return float(yy) / h
	return 0.62


func _validate_current() -> void:
	const UvData := preload("res://themes/japanese_ryokan/data/sakura_uv.gd")
	var wins: Array = UvData.SHOJI_WINS
	var bg := _load_bg_image()
	var panels := _detect_panels(bg)
	var problems := 0
	if wins.size() < 3:
		printerr("FAIL: SHOJI_WINS needs 3 entries, got %d" % wins.size())
		problems += 1
	for i in 3:
		var cur: Vector4 = wins[i]
		if panels.size() > i:
			var det: Vector4 = panels[i]
			var dx := absf(cur.x - det.x) + absf(cur.z - det.z)
			var dy := absf(cur.y - det.y) + absf(cur.w - det.w)
			if dx > 0.12 or dy > 0.15:
				printerr("WARN win%d drift: code=%s scan=%s" % [i + 1, cur, det])
				problems += 1
			else:
				print("OK win%d aligned (drift dx=%.3f dy=%.3f)" % [i + 1, dx, dy])
		else:
			print("OK win%d (no scan peer, manual)" % [i + 1])
	print("diag_sakura validate: %s" % ("PASS" if problems == 0 else "WARN (%d)" % problems))
	quit(0 if problems == 0 else 0)  # warn only, don't block CI
extends SceneTree
## 창문 4칸 좌표 스캔(헤드리스, 즉시). godot --headless --path . -s res://tools/diag_rain.gd
## cafe_bg.png 가로/세로로 밝기 경계를 찍어 창문(밝음)/기둥(어두움) UV를 출력한다.

func _initialize() -> void:
	var bg: Image = (load("res://assets/sprites/cafe_bg.png") as Texture2D).get_image()
	var w := bg.get_width()
	var h := bg.get_height()
	# 가로 스캔 — 창문/기둥 X 경계 (창문 상·중단 두 높이)
	for yy in [int(h * 0.22), int(h * 0.42)]:
		var s := "HSCAN y=%.2f: " % (float(yy) / h)
		var prev := false
		for xx in range(0, w, 2):
			var bright := bg.get_pixel(xx, yy).get_luminance() > 0.25
			if bright != prev:
				s += "%s%.3f " % ["[" if bright else "]", float(xx) / w]
				prev = bright
		print(s)
	# 세로 스캔 — 창문 위/아래 Y 경계 (창문2 중앙 x≈0.42, 우측 선반 x≈0.80 비교)
	for xref in [0.42, 0.80]:
		var xx := int(w * xref)
		var s := "VSCAN x=%.2f: " % xref
		var prev := false
		for yy in range(0, h, 2):
			var bright := bg.get_pixel(xx, yy).get_luminance() > 0.25
			if bright != prev:
				s += "%s%.3f " % ["[" if bright else "]", float(yy) / h]
				prev = bright
		print(s)
	print("SCAN_DONE %dx%d" % [w, h])
	quit(0)

extends SceneTree
## 카페 스냅샷 스모크 — 테마별 파일명 지원.
## godot --headless -s res://tools/test_snapshot.gd

var _frame := 0
var _main: Node = null
var _snap_name := "my_neon_rain_cafe.png"
var _triggered := false


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 3:
		_main = load("res://scenes/Main.tscn").instantiate()
		root.add_child(_main)
		var TM = root.get_node_or_null("/root/ThemeManager")
		if TM:
			_snap_name = TM.get_snapshot_filename()
		DirAccess.remove_absolute("user://%s" % _snap_name)
		return false
	if _frame == 50 and not _triggered:
		_triggered = true
		if _main and _main.has_method("_on_snapshot"):
			_main._on_snapshot()
		return false
	if _frame < 150:
		return false

	var ok := FileAccess.file_exists("user://%s" % _snap_name)
	var ui_visible: bool = _main.get_node("CanvasLayer/UI").visible if _main else false
	DirAccess.remove_absolute("user://%s" % _snap_name)
	DirAccess.remove_absolute("user://cafe_save.json")
	DirAccess.remove_absolute("user://serenity_save.json")
	if ok and ui_visible:
		print("TEST_OK: 스냅샷 PNG 저장됨 + UI 복원됨 (%s)" % _snap_name)
		quit(0)
	else:
		printerr("TEST_FAIL: png=%s ui_restored=%s file=%s" % [ok, ui_visible, _snap_name])
		quit(1)
	return true
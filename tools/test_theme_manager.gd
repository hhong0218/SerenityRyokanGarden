extends SceneTree
## ThemeManager 헤드리스 테스트
## godot --headless -s res://tools/test_theme_manager.gd

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var TM = root.get_node_or_null("/root/ThemeManager")
	if TM == null:
		printerr("TEST_FAIL: ThemeManager autoload missing")
		quit(1)
		return true
	var ok := _test_registry(TM) and _test_switch(TM)
	print("test_theme_manager: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
	return true


func _test_registry(tm: Node) -> bool:
	if tm.get_active_id() not in tm.THEME_IDS:
		printerr("invalid active theme")
		return false
	if tm.get_decor_dir() == "":
		printerr("decor dir empty")
		return false
	if tm.get_tech_nodes().is_empty():
		printerr("tech nodes empty")
		return false
	return true


func _test_switch(tm: Node) -> bool:
	var before: String = tm.get_active_id()
	var other: String = tm.THEME_CYBERPUNK if before == tm.THEME_JAPANESE_RYOKAN else tm.THEME_JAPANESE_RYOKAN
	if not tm.set_theme(other, false):
		printerr("set_theme failed")
		return false
	if tm.get_active_id() != other:
		printerr("theme id mismatch")
		return false
	tm.set_theme(before, false)
	return true
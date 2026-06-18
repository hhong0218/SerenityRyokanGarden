extends SceneTree
## Ryokan content scale check — 60 nodes, 53+ free decor, 5 DLC packs.
## godot --headless -s res://tools/verify_ryokan_content.gd

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var TM = root.get_node_or_null("/root/ThemeManager")
	if TM == null:
		printerr("FAIL: ThemeManager missing")
		quit(1)
		return true
	TM.set_theme(TM.THEME_JAPANESE_RYOKAN, false)
	var nodes: Dictionary = TM.get_tech_nodes()
	var node_count := nodes.size()
	var decor_ids: Array = TM.get_decor_index_ids()
	var packs: Dictionary = TM.get_premium_packs()
	var problems := 0
	if node_count < 60:
		printerr("FAIL: tech nodes %d < 60" % node_count)
		problems += 1
	else:
		print("OK: tech nodes = %d" % node_count)
	var free_decor := 0
	for id in decor_ids:
		var res: Resource = load(TM.get_decor_dir() + str(id) + ".tres")
		if res and not bool(res.get("is_premium")):
			free_decor += 1
	if free_decor < 53:
		printerr("FAIL: free decor %d < 53" % free_decor)
		problems += 1
	else:
		print("OK: free decor = %d (total index %d)" % [free_decor, decor_ids.size()])
	if packs.size() < 5:
		printerr("FAIL: premium packs %d < 5" % packs.size())
		problems += 1
	else:
		print("OK: premium packs = %d" % packs.size())
	# bg assets
	for path in [
		"res://themes/japanese_ryokan/sprites/ryokan_bg.png",
		"res://themes/japanese_ryokan/sprites/sakura_petals_tile.png",
	]:
		if not FileAccess.file_exists(path):
			printerr("FAIL: missing %s" % path)
			problems += 1
		else:
			print("OK: %s" % path)
	print("verify_ryokan_content: %s" % ("PASS" if problems == 0 else "FAIL (%d)" % problems))
	quit(0 if problems == 0 else 1)
	return true
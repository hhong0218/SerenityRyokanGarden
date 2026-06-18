extends SceneTree
## Ryokan tech tree unlock flow — mirrors cyberpunk test for japanese_ryokan theme.
## godot --headless -s res://tools/test_ryokan_unlock.gd

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var fails: Array = []
	var TM = root.get_node_or_null("/root/ThemeManager")
	var SM = root.get_node_or_null("/root/SaveManager")
	var TT = root.get_node_or_null("/root/TechTree")
	if TM == null or SM == null or TT == null:
		printerr("TEST_FAIL: autoload missing")
		quit(1)
		return true

	TM.set_theme(TM.THEME_JAPANESE_RYOKAN, false)
	SM.data["unlocked_nodes"] = []
	SM.data["unlocked_menu"] = []
	SM.data["owned_decor"] = []
	SM.data["total_earnings"] = 0
	SM.data["coins_spent"] = 0
	SM._ensure_root_nodes()

	var free_ids = TT.free_nodes()
	if free_ids.size() < 5:
		fails.append("free_nodes %d (기대 5+)" % free_ids.size())
	if not SM.is_menu_unlocked("usucha"):
		fails.append("usucha 미해금")
	if not SM.owns_decor("cnt_wooden"):
		fails.append("cnt_wooden 미소유")
	if not SM.owns_decor("wp_washi_cream"):
		fails.append("wp_washi_cream 미소유")

	SM.add_coins(500, "test")
	if not TT.can_unlock("matcha_latte"):
		fails.append("matcha_latte can_unlock=false")
	elif not SM.unlock_tech_node("matcha_latte"):
		fails.append("matcha_latte 해금 실패")
	elif not SM.is_menu_unlocked("matcha_latte"):
		fails.append("matcha_latte 메뉴 미반영")

	if not SM.unlock_tech_node("stone_lantern"):
		fails.append("stone_lantern 해금 실패")
	elif not SM.owns_decor("stone_lantern"):
		fails.append("stone_lantern 미소유")

	DirAccess.remove_absolute("user://serenity_save.json")

	if fails.is_empty():
		print("TEST_OK: ryokan 해금 플로우 통과 (free=%d)" % free_ids.size())
		quit(0)
	else:
		printerr("TEST_FAIL: %d개" % fails.size())
		for f in fails:
			printerr("  - " + f)
		quit(1)
	return true
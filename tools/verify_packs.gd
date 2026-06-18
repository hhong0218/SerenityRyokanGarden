extends SceneTree

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var DC = root.get_node_or_null("/root/DecorCatalog")
	if DC == null:
		printerr("FAIL: DecorCatalog missing")
		quit(1)
		return true
	var total_missing := 0
	for pack_id in DC.PREMIUM_PACKS:
		var pack: Dictionary = DC.get_premium_pack(pack_id)
		var items: Array = pack.get("items", [])
		print("== %s (%s) — %d종 ==" % [pack_id, pack.get("price_label",""), items.size()])
		for id in items:
			var it: Resource = DC.get_item(id)
			if it == null:
				print("   MISSING tres: ", id)
				total_missing += 1
			elif not bool(it.get("is_premium")) or str(it.get("premium_pack")) != pack_id:
				print("   FLAG MISMATCH: %s premium=%s pack=%s" % [id, it.get("is_premium"), it.get("premium_pack")])
				total_missing += 1
	print("TOTAL PROBLEMS: ", total_missing)
	quit(0 if total_missing == 0 else 1)
	return true

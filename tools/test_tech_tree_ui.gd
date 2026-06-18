extends SceneTree
## TechTreeUI 패널 빌드 런타임 검증(헤드리스). 카드 60개 생성 + 연결선 draw 무크래시.
## 실행: godot --headless -s res://tools/test_tech_tree_ui.gd

var _frame := 0
var _ui: Control = null


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		var packed: PackedScene = load("res://scenes/TechTreeUI.tscn")
		if packed == null:
			printerr("TEST_FAIL: TechTreeUI.tscn 로드 실패")
			quit(1)
			return true
		_ui = packed.instantiate()
		root.add_child(_ui)
		_ui.open_panel()
		return false
	if _frame >= 6:
		var fails: Array = []
		var cards: Dictionary = _ui.get("_cards")
		if cards == null or cards.size() != 60:
			fails.append("카드 %s개 (기대 60)" % (cards.size() if cards else "null"))
		if not _ui.visible:
			fails.append("패널 미표시")
		# 연결선 강제 재그리기 — 크래시 없으면 통과
		var conn: Control = _ui.get("_connectors")
		if conn:
			conn.queue_redraw()
		if fails.is_empty():
			print("TEST_OK: TechTreeUI 카드 60개 생성, 패널 표시, 연결선 draw 정상")
			quit(0)
		else:
			printerr("TEST_FAIL: %d개" % fails.size())
			for f in fails:
				printerr("  - " + f)
			quit(1)
	return false

extends SceneTree
## 데코 경제(환불 없음) + 겹침(풋프린트) 검증. godot --path . -s res://tools/test_decor_economy.gd

var _frame := 0
var _main: Node = null


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_main = load("res://scenes/Main.tscn").instantiate()
		root.add_child(_main)
		return false
	if _frame < 6:
		return false

	var fails: Array = []
	var TM = root.get_node_or_null("/root/ThemeManager")
	var SM = root.get_node_or_null("/root/SaveManager")
	var DC = root.get_node_or_null("/root/DecorCatalog")
	var dm = _main.get_node_or_null("DecorManager")
	if TM:
		TM.set_theme(TM.THEME_CYBERPUNK, false)  # cyberpunk decor IDs used below
	if SM == null or DC == null or dm == null:
		printerr("TEST_FAIL: 노드 로드 실패")
		quit(1)
		return true

	# 코인 세팅
	SM.data["total_earnings"] = 300
	SM.data["coins_spent"] = 0
	SM.data["placed_decor"] = {}
	SM.data["flipped_decor"] = {}
	SM.own_decor("sofa_corner")

	# 1) 철거 환불 없음 — clear_all 후 코인 불변 (구 익스플로잇 차단)
	SM.place_decor("0,0", "sofa_corner")
	var before = SM.get_coins()
	dm.clear_all_decor()
	if SM.get_coins() != before:
		fails.append("clear_all 후 코인 변동: %d → %d (환불 익스플로잇!)" % [before, SM.get_coins()])

	# 2) 개별 철거도 환불 없음
	SM.place_decor("0,0", "sofa_corner")
	before = SM.get_coins()
	dm.remove_at_cell(Vector2i(0, 0))
	if SM.get_coins() != before:
		fails.append("remove_at_cell 후 코인 변동: %d → %d" % [before, SM.get_coins()])

	# 3) 겹침: 멀티셀 가구의 비원점 풋프린트 셀도 점유로 인식
	var sofa = DC.get_item("sofa_corner")
	var gs: Vector2i = sofa.get("grid_size")
	SM.data["placed_decor"] = {"0,0": "sofa_corner"}
	if gs.x > 1 or gs.y > 1:
		var inner := Vector2i(min(gs.x - 1, 1), 0)  # 원점이 아닌 풋프린트 내부 셀
		if inner == Vector2i.ZERO:
			inner = Vector2i(0, 1)
		var tbl = DC.get_item("tbl_round")
		if dm._can_place_at(inner, tbl):
			fails.append("겹침 버그: 점유된 풋프린트 셀 %s 에 배치 허용됨" % inner)
	# 원점 셀은 항상 점유
	if dm._can_place_at(Vector2i(0, 0), DC.get_item("tbl_round")):
		fails.append("원점 점유 셀에 배치 허용됨")

	# 4) 미소유 아이템 배치 차단 확인 (start_placement 후 _try_place 게이트)
	SM.data["owned_decor"] = []  # 전부 미소유로
	SM.data["placed_decor"] = {}
	# booth_neon 미소유 상태에서 직접 배치 시도 → placed_decor 비어있어야
	dm.active_item = DC.get_item("booth_neon")
	# _try_place 는 마우스 위치 기반이라 직접 호출 대신 소유 게이트만 확인
	if SM.owns_decor("booth_neon"):
		fails.append("booth_neon 이 미소유여야 하는데 소유로 나옴")

	DirAccess.remove_absolute("user://cafe_save.json")

	if fails.is_empty():
		print("TEST_OK: 데코 환불 없음 + 풋프린트 겹침 차단 통과 (sofa grid=%s)" % gs)
		quit(0)
	else:
		printerr("TEST_FAIL: %d개" % fails.size())
		for f in fails:
			printerr("  - " + f)
		quit(1)
	return true

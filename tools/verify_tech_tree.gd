extends SceneTree
## 헤드리스 테크트리 무결성 검증.
## 실행: godot --headless -s res://tools/verify_tech_tree.gd
## 첫 프레임(_process)에서 검사 — 그때는 autoload _ready 완료(DecorCatalog 로드됨).

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var errors: Array = []

	# autoload는 -s 스크립트 모드에서 전역 식별자로 안 잡혀 런타임 조회한다.
	var TechTree = root.get_node_or_null("/root/TechTree")
	var RecipeBook = root.get_node_or_null("/root/RecipeBook")
	var DecorCatalog = root.get_node_or_null("/root/DecorCatalog")
	if TechTree == null or RecipeBook == null or DecorCatalog == null:
		printerr("VERIFY_FAIL: autoload 로드 실패 (TechTree/RecipeBook/DecorCatalog)")
		quit(1)
		return true

	var nodes: Dictionary = TechTree.NODES

	# 1) 분기 id 유효 + 분기별 노드 수 집계 (분기/노드 수는 가변 — 콘텐츠 확장 허용)
	var branch_count := {}
	for id in nodes:
		var b: String = nodes[id]["branch"]
		if not TechTree.BRANCHES.has(b):
			errors.append("%s: 알 수 없는 분기 '%s'" % [id, b])
		branch_count[b] = int(branch_count.get(b, 0)) + 1
	for b in TechTree.BRANCHES:
		if int(branch_count.get(b, 0)) < 1:
			errors.append("분기 '%s' 에 노드가 없음" % b)

	# 3) unlock_type별 카운트 + unlock_id 실재 검증
	var type_count := {"menu": 0, "decor": 0, "track": 0}
	for id in nodes:
		var n: Dictionary = nodes[id]
		var t: String = n.get("unlock_type", "")
		var uid: String = n.get("unlock_id", "")
		if not type_count.has(t):
			errors.append("%s: 알 수 없는 unlock_type '%s'" % [id, t])
			continue
		type_count[t] = type_count[t] + 1
		match t:
			"menu":
				if not RecipeBook.RECIPES.has(uid):
					errors.append("%s: 메뉴 '%s' 가 RECIPES에 없음" % [id, uid])
			"decor":
				if DecorCatalog.get_item(uid) == null:
					errors.append("%s: 데코 '%s' 가 카탈로그에 없음" % [id, uid])
				else:
					var item: Resource = DecorCatalog.get_item(uid)
					if item.is_premium:
						errors.append("%s: 데코 '%s' 는 유료 프리미엄 — 트리 제외 대상" % [id, uid])
			"track":
				if not TechTree.TRACK_PATHS.has(uid):
					errors.append("%s: 트랙 '%s' 가 TRACK_PATHS에 없음" % [id, uid])

	# 메뉴 12 고정. 음악은 테크트리 밖으로 분리 → 트랙 노드 0개. 데코는 나머지 전부.
	if type_count["menu"] != 12:
		errors.append("메뉴 노드 %d개 (기대 12)" % type_count["menu"])
	if type_count["track"] != 0:
		errors.append("트랙 노드 %d개 (기대 0 — 음악은 테크트리 밖)" % type_count["track"])
	if type_count["decor"] != nodes.size() - type_count["menu"] - type_count["track"]:
		errors.append("데코 노드 수 불일치")

	# 4) requires 가 전부 유효 노드 id
	for id in nodes:
		for req in nodes[id].get("requires", []):
			if not nodes.has(req):
				errors.append("%s: requires '%s' 가 존재하지 않는 노드" % [id, req])
			if req == id:
				errors.append("%s: 자기 자신을 requires" % id)

	# 5) 비용 >= 0, 루트(비용0+선행없음) 최소 1개
	var roots = TechTree.root_nodes()
	if roots.is_empty():
		errors.append("루트 노드(비용0+선행없음) 없음")
	for id in nodes:
		if TechTree.node_cost(id) < 0:
			errors.append("%s: 비용 음수" % id)

	# 6) 메뉴 12종 전부 트리에 매핑됐는지 (역방향)
	var mapped_menus := {}
	for id in nodes:
		if nodes[id]["unlock_type"] == "menu":
			mapped_menus[nodes[id]["unlock_id"]] = true
	for drink in RecipeBook.RECIPES:
		if not mapped_menus.has(drink):
			errors.append("레시피 '%s' 가 어떤 노드에도 매핑 안 됨" % drink)

	if errors.is_empty():
		print("VERIFY_OK: %d노드 (메뉴%d/데코%d/트랙%d), 분기%d개, 루트 %d개" % [nodes.size(), type_count["menu"], type_count["decor"], type_count["track"], TechTree.BRANCHES.size(), roots.size()])
		quit(0)
	else:
		printerr("VERIFY_FAIL: %d개 오류" % errors.size())
		for e in errors:
			printerr("  - " + e)
		quit(1)
	return true

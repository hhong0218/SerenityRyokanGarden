extends SceneTree
## 테크트리 해금 플로우 헤드리스 통합 테스트.
## 실행: godot --headless -s res://tools/test_tech_tree_unlock.gd
## 끝에 테스트로 더럽혀진 세이브를 삭제해 개발 세이브를 깨끗이 둔다.

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var fails: Array = []
	var TM = root.get_node_or_null("/root/ThemeManager")
	var SM = root.get_node_or_null("/root/SaveManager")
	var TT = root.get_node_or_null("/root/TechTree")
	if TM:
		TM.set_theme(TM.THEME_CYBERPUNK, false)
	if SM == null or TT == null:
		printerr("TEST_FAIL: autoload 로드 실패")
		quit(1)
		return true

	# 결정론적 시작 상태로 리셋 (이전 세이브/캡처 잔재 무시)
	SM.data["unlocked_nodes"] = []
	SM.data["unlocked_ingredients"] = []
	SM.data["unlocked_menu"] = []
	SM.data["owned_decor"] = []
	SM.data["total_earnings"] = 0
	SM.data["coins_spent"] = 0
	SM._ensure_root_nodes()

	# 1) 스타터(비용0) 노드 7개 자동 해금 (음악 트랙은 테크트리 밖으로 분리됨)
	var free_ids = TT.free_nodes()
	for fid in free_ids:
		if not SM.is_node_unlocked(fid):
			fails.append("스타터 노드 미해금: %s" % fid)
	if free_ids.size() != 7:
		fails.append("free_nodes %d개 (기대 7)" % free_ids.size())

	# 2) 스타터 메뉴/데코 효과 반영
	if not SM.is_menu_unlocked("americano"):
		fails.append("americano 메뉴 미해금")
	if not SM.is_menu_unlocked("latte"):
		fails.append("latte 메뉴 미해금")
	if not SM.owns_decor("cnt_classic"):
		fails.append("cnt_classic 데코 미소유")

	# 3) 잠긴 노드는 해금 불가 (선행 미충족)
	if SM.is_node_unlocked("signature"):
		fails.append("signature 가 시작부터 해금됨(버그)")
	if TT.can_unlock("signature"):
		fails.append("signature 선행 미충족인데 can_unlock=true")
	if SM.unlock_tech_node("signature"):
		fails.append("signature 잠김인데 unlock 성공(버그)")

	# 4) 골드 지급 후 메뉴 노드 해금 → 골드 차감 + 메뉴/재료 반영
	SM.add_coins(1000, "test")
	var before = SM.get_coins()
	var cost = TT.node_cost("coldbrew")   # tier2 = 70, 선행 latte(무료)
	if not TT.can_unlock("coldbrew"):
		fails.append("coldbrew can_unlock=false (선행 latte 무료인데)")
	if not SM.unlock_tech_node("coldbrew"):
		fails.append("coldbrew 해금 실패")
	else:
		if SM.get_coins() != before - cost:
			fails.append("골드 차감 오류: %d → %d (기대 -%d)" % [before, SM.get_coins(), cost])
		if not SM.is_menu_unlocked("coldbrew"):
			fails.append("coldbrew 메뉴 미반영")
		if not SM.is_ingredient_unlocked("coldbrew_b"):
			fails.append("coldbrew 재료(coldbrew_b) 미해금")

	# 5) 데코 노드 해금 → 소유 반영
	if not SM.unlock_tech_node("stool_bar"):
		fails.append("stool_bar 해금 실패")
	elif not SM.owns_decor("stool_bar"):
		fails.append("stool_bar 데코 미소유")

	# 6) 무드 분기 데코 해금 (음악 트랙은 테크트리 밖이라 speaker_pair로 검증)
	if not SM.unlock_tech_node("speaker_pair"):
		fails.append("speaker_pair 해금 실패")
	elif not SM.owns_decor("speaker_pair"):
		fails.append("speaker_pair 데코 미반영")

	# 7) 이미 해금된 노드 재해금 불가
	if SM.unlock_tech_node("coldbrew"):
		fails.append("coldbrew 재해금 성공(버그)")

	# 테스트 세이브 정리
	DirAccess.remove_absolute("user://cafe_save.json")
	DirAccess.remove_absolute("user://serenity_save.json")

	if fails.is_empty():
		print("TEST_OK: 해금 플로우 7항목 통과")
		quit(0)
	else:
		printerr("TEST_FAIL: %d개" % fails.size())
		for f in fails:
			printerr("  - " + f)
		quit(1)
	return true

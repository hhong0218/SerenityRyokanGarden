extends SceneTree
## i18n 무결성 + 전환 동작 헤드리스 테스트.
## godot --headless -s res://tools/test_locale.gd

var _done := false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var fails: Array = []
	var L = root.get_node_or_null("/root/Locale")
	var TT = root.get_node_or_null("/root/TechTree")
	if L == null or TT == null:
		printerr("TEST_FAIL: autoload 로드 실패")
		quit(1)
		return true

	DirAccess.remove_absolute("user://serenity_save.json")
	DirAccess.remove_absolute("user://cafe_save.json")
	L.set_locale("en")

	var codes: Array = []
	for loc in L.LOCALES:
		codes.append(loc["code"])

	# 1) 모든 키가 모든 언어 번역을 가짐 (빈 문자열 금지)
	var missing := 0
	for key in L.STRINGS:
		var row: Dictionary = L.STRINGS[key]
		for code in codes:
			if not row.has(code) or str(row[code]) == "":
				fails.append("키 '%s' 에 '%s' 번역 누락" % [key, code])
				missing += 1
	if missing == 0:
		print("  · 키 %d개 × 언어 %d개 전부 채워짐" % [L.STRINGS.size(), codes.size()])

	# 2) 기본 언어 = en
	if L.current() != "en":
		fails.append("기본 언어가 en 아님: %s" % L.current())

	# 3) 전환 동작: en/ko/ja 에서 같은 키가 서로 다른(혹은 정의된) 값 반환
	L.set_locale("en")
	var en_serve = L.t("BTN_SERVE")
	L.set_locale("ko")
	var ko_serve = L.t("BTN_SERVE")
	L.set_locale("ja")
	var ja_serve = L.t("BTN_SERVE")
	if en_serve != "☕ Serve":
		fails.append("en BTN_SERVE = '%s' (기대 '☕ Serve')" % en_serve)
	if ko_serve != "☕ 서빙":
		fails.append("ko BTN_SERVE = '%s'" % ko_serve)
	if ja_serve != "☕ 提供":
		fails.append("ja BTN_SERVE = '%s'" % ja_serve)

	# 4) 잘못된 코드 무시 + 없는 키는 키 자체 반환
	L.set_locale("xx")  # 무시돼야 함 (현재 ja 유지)
	if L.current() != "ja":
		fails.append("잘못된 locale 'xx' 가 적용됨")
	if L.t("NO_SUCH_KEY") != "NO_SUCH_KEY":
		fails.append("없는 키 폴백 실패")

	# 5) 모든 테크트리 노드가 현지화 이름을 가짐(키 누출/빈값 없음) — en 기준
	L.set_locale("en")
	for node_id in TT.NODES:
		var nm: String = TT.node_name(node_id)
		if nm == "" or nm.begins_with("DRINK_") or nm.begins_with("DECOR_"):
			fails.append("노드 '%s' 이름 미해석: '%s'" % [node_id, nm])

	DirAccess.remove_absolute("user://cafe_save.json")

	if fails.is_empty():
		print("TEST_OK: i18n 무결성 + 전환 + 노드명 전부 통과")
		quit(0)
	else:
		printerr("TEST_FAIL: %d개" % fails.size())
		for f in fails:
			printerr("  - " + f)
		quit(1)
	return true

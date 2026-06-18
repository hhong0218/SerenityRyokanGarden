extends SceneTree
## 카페 렌더 캡처(창 모드 필요, --headless 아님). 비/비주얼라이저 육안 검증용.
## 실행: godot --path . -s res://tools/capture_cafe.gd
## CAP1(_cap_ui.png): UI표시 + 음악 일시정지 → 비주얼라이저 대기웨이브 + 우측 선반 비
## CAP2(_cap_clean.png): UI숨김 → 깔끔한 카페 전체, 비가 유리에만 있는지

func _initialize() -> void:
	_run()


func _run() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)  # 캡처 중 무음
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	for i in 40:
		await process_frame
	# 음악 일시정지 → is_playing=false → 비주얼라이저가 대기 웨이브(높이 변화)로 그려짐
	var mp: Node = main.get_node_or_null("CanvasLayer/UI/MusicPlayer")
	if mp:
		var bgp: Variant = mp.get("_bg_player")
		if bgp:
			bgp.stream_paused = true
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://_cap_ui.png")
	print("CAP1_OK ui-visible")
	# UI 숨기고 깔끔한 카페 전체샷
	var ui: Node = main.get_node_or_null("CanvasLayer/UI")
	if ui:
		ui.visible = false
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var clean := root.get_texture().get_image()
	clean.save_png("res://_cap_clean.png")
	var cw := clean.get_width()
	var ch := clean.get_height()
	# 창문 띠 고해상도 크롭 — 기둥/선반/벽 건조 확인용
	clean.get_region(Rect2i(0, int(ch * 0.06), cw, int(ch * 0.48))).save_png("res://_cap_band.png")
	print("CAP2_OK clean + band")
	quit(0)

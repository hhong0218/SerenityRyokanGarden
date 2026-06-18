extends Node2D

signal placement_started(item: Resource)
signal placement_cancelled
signal placement_confirmed(item: Resource, cell: Vector2i)

const TILE_SIZE := 32
const GRID_ORIGIN := Vector2(160, 280)
const PLACEABLE_RECT := Rect2i(-6, -9, 48, 26)   # 화면 전체(선반·벽 포함) 어디든 배치
const CELL_PX := 60.0   # 가구 1칸당 화면 표시 크기(px) — 가장 긴 변 기준

@export var decor_root: Node2D
@export var ghost: Sprite2D

var active_item: Resource = null
var _ghost_flip := false
var _removing := false


func _ready() -> void:
	if ghost:
		ghost.visible = false
		ghost.modulate = Color(0.4, 1.0, 0.5, 0.65)
	SaveManager.decor_changed.connect(_restore_placed)
	call_deferred("_ensure_default_furnish")
	call_deferred("_restore_placed")


## 첫 실행 시 카페가 비어 보이지 않게 기본 가구 자동 배치(무료, 1회)
func _ensure_default_furnish() -> void:
	# 자동배치 폐지 — 유저가 직접 화면 전체에 배치. 기존 몰린 배치는 1회 정리.
	if bool(SaveManager.data.get("furnish_reset_v4", false)):
		return
	SaveManager.data["placed_decor"] = {}
	SaveManager.data["furnish_reset_v4"] = true
	SaveManager.save_game()


func _unhandled_input(event: InputEvent) -> void:
	# 철거 모드 — 가구 클릭해서 제거(환불)
	if _removing:
		if event is InputEventMouseButton:
			var rmb := event as InputEventMouseButton
			if rmb.button_index == MOUSE_BUTTON_LEFT and rmb.pressed:
				remove_at_mouse()
			elif rmb.button_index == MOUSE_BUTTON_RIGHT and rmb.pressed:
				cancel_removal()
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			cancel_removal()
		return

	if active_item == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_try_place()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			cancel_placement()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			cancel_placement()
		elif event.keycode == KEY_F or event.keycode == KEY_R:
			_ghost_flip = not _ghost_flip   # 좌우 반전(키 홀드 시 깜빡임 방지: echo 무시)


func _process(_delta: float) -> void:
	_flicker_neon()
	if active_item == null or ghost == null:
		return
	var cell := _mouse_to_cell(get_global_mouse_position())
	var world := _cell_to_world(cell)
	ghost.global_position = world
	ghost.scale = _sprite_scale(active_item, ghost.texture)
	ghost.flip_h = _ghost_flip
	var ok := _can_place_at(cell, active_item)
	ghost.modulate = Color(0.4, 1.0, 0.5, 0.7) if ok else Color(1.0, 0.35, 0.35, 0.7)
	queue_redraw()


func _draw() -> void:
	# 화면 전체 배치라 가이드 영역 표시 없음(고스트 초록/빨강으로 충분)
	pass


## 네온 간판 깜박임 — 잔잔한 글로우 펄스 + 가끔 짧게 꺼지는(이중) 진짜 네온 느낌
func _flicker_neon() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for spr in get_tree().get_nodes_in_group("neon_decor"):
		if not (spr is CanvasItem):
			continue
		var ph: float = spr.get_meta("flicker_phase", 0.0)
		var glow := 0.86 + 0.14 * sin(t * 2.4 + ph)   # 은은한 숨쉬기
		var f := fmod(t * 0.8 + ph, 5.3)                # 약 5.3초마다 깜박 사이클
		if f < 0.09 or (f > 0.15 and f < 0.21):         # 짧게 두 번 꺼짐(faulty neon)
			glow *= 0.32
		spr.self_modulate.a = glow


func start_placement(item: Resource) -> void:
	if item == null:
		return
	if item.is_global():
		_apply_global(item)
		return
	_removing = false
	_ghost_flip = false
	active_item = item
	if ghost:
		ghost.texture = _texture_for(item)
		ghost.flip_h = false
		ghost.visible = true
	placement_started.emit(item)
	_hint(Locale.t("DECOR_HINT_PLACE"))


## 철거 모드 시작 — 바닥의 가구를 클릭해 제거(환불)
func start_removal() -> void:
	cancel_placement()
	_removing = true
	_hint(Locale.t("DECOR_HINT_REMOVE"))


func cancel_removal() -> void:
	_removing = false


func _hint(text: String) -> void:
	var root := get_node_or_null("/root/Main/YSortRoot")
	if root == null:
		return
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 430)
	root.add_child(floater)
	floater.show_text(text, Color(0.7, 1.0, 0.85))


func cancel_placement() -> void:
	active_item = null
	if ghost:
		ghost.visible = false
	queue_redraw()
	placement_cancelled.emit()


func _apply_global(item: Resource) -> void:
	if item.price > 0 and not SaveManager.owns_decor(item.id):
		if not SaveManager.spend_coins(item.price):
			return
	SaveManager.set_active_surface(item.category, item.id)
	var bg := get_tree().get_first_node_in_group("cafe_background")
	if bg and bg.has_method("apply_surfaces"):
		bg.apply_surfaces()


func _try_place() -> void:
	if active_item == null:
		return
	var cell := _mouse_to_cell(get_global_mouse_position())
	if not _can_place_at(cell, active_item):
		_feedback(Locale.t("DECOR_OCCUPIED"))
		return
	# 소유는 테크트리/스타터/리워드로만 — 미소유는 배치 불가(코인 차감 없음)
	if not SaveManager.owns_decor(active_item.id):
		_feedback(Locale.t("DECOR_NEED_UNLOCK"))
		cancel_placement()
		return
	var key := "%d,%d" % [cell.x, cell.y]
	# place_decor 가 decor_changed 를 emit → _restore_placed 가 새 셀 포함 전체를 재생성하므로
	# 여기서 _spawn_sprite 를 또 부르면 스프라이트가 2장 겹친다(중복 제거).
	SaveManager.place_decor(key, active_item.id, _ghost_flip)
	placement_confirmed.emit(active_item, cell)
	_achievement_mgr().evaluate()
	_feedback(Locale.t("DECOR_PLACED"))
	cancel_placement()


func _feedback(text: String) -> void:
	var root := get_node_or_null("/root/Main/YSortRoot")
	if root == null:
		return
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = get_global_mouse_position() + Vector2(0, -20)
	root.add_child(floater)
	floater.show_text(text, Color(1, 0.85, 0.95))


func remove_at_mouse() -> void:
	if decor_root == null:
		return
	# 클릭 지점에서 가장 가까운 배치 가구를 제거(빗나가도 잘 잡히게)
	var m := get_global_mouse_position()
	var nearest: Node2D = null
	var best := 1.0e20
	for child in decor_root.get_children():
		if child is Node2D:
			var d: float = (child as Node2D).global_position.distance_to(m)
			if d < best:
				best = d
				nearest = child
	if nearest != null and best < 110.0:
		var key := str(nearest.get_meta("cell_key", ""))
		var parts := key.split(",")
		if parts.size() == 2:
			remove_at_cell(Vector2i(int(parts[0]), int(parts[1])))
	else:
		_feedback(Locale.t("DECOR_NONE_NEAR"))


## 전체 철거(일괄) — 모든 배치 가구 제거. 소유는 유지(테크트리 해금분), 환불 없음.
func clear_all_decor() -> void:
	SaveManager.data["placed_decor"] = {}
	SaveManager.data["flipped_decor"] = {}
	SaveManager.decor_changed.emit()
	SaveManager.save_game()
	_feedback(Locale.t("DECOR_REMOVE_ALL_DONE"))


func remove_at_cell(cell: Vector2i) -> void:
	var key := "%d,%d" % [cell.x, cell.y]
	var item_id := SaveManager.remove_placed(key)
	if item_id == "":
		return
	# remove_placed 가 decor_changed emit → _restore_placed 가 전체 재구성하므로 별도 제거 불필요
	_achievement_mgr().evaluate()
	_feedback(Locale.t("DECOR_REMOVE_DONE"))


func reload_from_save() -> void:
	_restore_placed()


func _restore_placed() -> void:
	if decor_root == null:
		return
	for child in decor_root.get_children():
		child.queue_free()
	var placed: Dictionary = SaveManager.get_placed_decor()
	var stale: Array = []
	for key in placed:
		var item_id: String = placed[key]
		var parts: PackedStringArray = key.split(",")
		if parts.size() != 2:
			stale.append(key)
			continue
		var cell := Vector2i(int(parts[0]), int(parts[1]))
		var item: Resource = DecorCatalog.get_item(item_id)
		if item:
			_spawn_sprite(item, cell, SaveManager.is_decor_flipped(key))
		else:
			stale.append(key)   # 카탈로그에서 사라진 데코 → 유령 점유 제거(보이지 않는 칸 차단 방지)
	if not stale.is_empty():
		for key in stale:
			placed.erase(key)
		SaveManager.save_game()


func _spawn_sprite(item: Resource, cell: Vector2i, flip: bool = false) -> void:
	if decor_root == null:
		return
	var spr := Sprite2D.new()
	spr.texture = _texture_for(item)
	spr.position = _cell_to_world(cell)
	spr.scale = _sprite_scale(item, spr.texture)
	spr.flip_h = flip
	spr.y_sort_enabled = true
	spr.set_meta("cell_key", "%d,%d" % [cell.x, cell.y])
	# 네온 간판은 깜박임 적용 (그룹 등록 + 사인별 위상)
	if str(item.get("category")) == "neon":
		spr.add_to_group("neon_decor")
		spr.set_meta("flicker_phase", randf() * 6.28)
	decor_root.add_child(spr)


func _remove_sprite_at(cell: Vector2i) -> void:
	if decor_root == null:
		return
	var key := "%d,%d" % [cell.x, cell.y]
	for child in decor_root.get_children():
		if child.get_meta("cell_key", "") == key:
			child.queue_free()


func _can_place_at(cell: Vector2i, item: Resource) -> bool:
	var size: Vector2i = item.get("grid_size")
	var occ := _occupied_cells()
	for x in range(size.x):
		for y in range(size.y):
			var c := cell + Vector2i(x, y)
			if not PLACEABLE_RECT.has_point(c):
				return false
			if occ.has("%d,%d" % [c.x, c.y]):
				return false
	return true


## 배치된 모든 가구의 grid_size 풋프린트 전체를 점유 셀로 펼친다.
## (placed_decor 는 원점 셀만 저장하므로, 멀티셀 가구 겹침을 막으려면 여기서 펼쳐야 함)
func _occupied_cells() -> Dictionary:
	var occ: Dictionary = {}
	var placed: Dictionary = SaveManager.get_placed_decor()
	for key in placed:
		var parts: PackedStringArray = key.split(",")
		if parts.size() != 2:
			continue
		var origin := Vector2i(int(parts[0]), int(parts[1]))
		var it: Resource = DecorCatalog.get_item(str(placed[key]))
		var gs: Vector2i = it.get("grid_size") if it else Vector2i(1, 1)
		for x in range(gs.x):
			for y in range(gs.y):
				occ["%d,%d" % [origin.x + x, origin.y + y]] = true
	return occ


func _mouse_to_cell(world_pos: Vector2) -> Vector2i:
	var local := world_pos - global_position - GRID_ORIGIN
	return Vector2i(floori(local.x / TILE_SIZE), floori(local.y / TILE_SIZE))


func _cell_to_world(cell: Vector2i) -> Vector2:
	return global_position + GRID_ORIGIN + Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)


func _sprite_scale(item: Resource, tex: Texture2D) -> Vector2:
	var gs := Vector2(item.get("grid_size"))
	if tex == null:
		return gs
	var ts := tex.get_size()
	var longest := maxf(ts.x, ts.y)
	if longest <= 0.0:
		return gs
	var target := maxf(gs.x, gs.y) * CELL_PX   # 큰 가구(소파)는 크게, 작은 것(고양이)은 작게
	var s := target / longest
	return Vector2(s, s)


func _texture_for(item: Resource) -> Texture2D:
	var tex: Texture2D = item.get("texture")
	if tex:
		return tex
	# AI 생성 스프라이트 — 테마별 decor sprite dir
	var sprite_dir := ThemeManager.get_decor_sprite_dir() if ThemeManager else "res://assets/sprites/decor/"
	var ai_path := "%s%s.png" % [sprite_dir, str(item.get("id"))]
	if ResourceLoader.exists(ai_path):
		var ai_tex: Texture2D = load(ai_path)
		if ai_tex:
			return ai_tex
	# 아트 전 placeholder — 카테고리별로 다른 실루엣(사각형 탈피)
	var size := 48
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cat := str(item.get("category"))
	match cat:
		"furniture": _ph_sofa(img)
		"audio": _ph_speaker(img)
		"neon", "lantern": _ph_neon(img)
		"pet": _ph_pet(img)
		"decor": _ph_plant(img)
		_: _ph_swatch(img, item)   # wallpaper / floor
	return ImageTexture.create_from_image(img)


func _fillr(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for px in range(x, x + w):
		for py in range(y, y + h):
			if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
				img.set_pixel(px, py, c)


func _ph_sofa(img: Image) -> void:
	var body := Color(0.5, 0.32, 0.6)
	var cush := Color(0.62, 0.42, 0.72)
	var leg := Color(0.25, 0.16, 0.3)
	_fillr(img, 7, 16, 34, 20, body)        # 등받이/몸체
	_fillr(img, 5, 20, 6, 16, body)         # 왼팔
	_fillr(img, 37, 20, 6, 16, body)        # 오른팔
	_fillr(img, 12, 22, 11, 9, cush)        # 쿠션1
	_fillr(img, 25, 22, 11, 9, cush)        # 쿠션2
	_fillr(img, 10, 36, 4, 6, leg)
	_fillr(img, 34, 36, 4, 6, leg)


func _ph_speaker(img: Image) -> void:
	var box := Color(0.16, 0.12, 0.22)
	var trim := Color(0.5, 0.85, 1.0)
	var cone := Color(0.35, 0.25, 0.45)
	_fillr(img, 9, 6, 30, 36, box)
	_fillr(img, 9, 6, 30, 2, trim)          # 상단 네온
	_fillr(img, 18, 12, 12, 12, cone)       # 우퍼
	_fillr(img, 20, 28, 8, 6, cone)         # 트위터
	_fillr(img, 21, 15, 6, 6, Color(0.1, 0.08, 0.14))


func _ph_neon(img: Image) -> void:
	var glow := Color(1.0, 0.35, 0.8, 0.9)
	var glow2 := Color(0.4, 0.9, 1.0, 0.9)
	_fillr(img, 6, 18, 36, 14, Color(0.08, 0.05, 0.14))
	_fillr(img, 6, 18, 36, 2, glow)
	_fillr(img, 6, 30, 36, 2, glow)
	_fillr(img, 10, 22, 4, 6, glow2)
	_fillr(img, 18, 22, 4, 6, glow2)
	_fillr(img, 26, 22, 4, 6, glow2)
	_fillr(img, 34, 22, 4, 6, glow2)


func _ph_pet(img: Image) -> void:
	var fur := Color(0.85, 0.65, 0.55)
	var dark := Color(0.2, 0.15, 0.18)
	_fillr(img, 16, 22, 18, 16, fur)        # 몸
	_fillr(img, 20, 12, 12, 12, fur)        # 머리
	_fillr(img, 19, 8, 4, 6, fur)           # 귀
	_fillr(img, 29, 8, 4, 6, fur)
	img.set_pixel(23, 17, dark)             # 눈
	img.set_pixel(28, 17, dark)
	_fillr(img, 33, 30, 6, 3, fur)          # 꼬리


func _ph_plant(img: Image) -> void:
	var pot := Color(0.6, 0.35, 0.25)
	var leaf := Color(0.3, 0.75, 0.45)
	var leaf2 := Color(0.4, 0.85, 0.55)
	_fillr(img, 17, 30, 14, 12, pot)        # 화분
	_fillr(img, 18, 14, 12, 16, leaf)       # 잎 본체
	_fillr(img, 13, 18, 6, 10, leaf2)       # 옆 잎
	_fillr(img, 29, 18, 6, 10, leaf2)
	_fillr(img, 22, 8, 4, 8, leaf2)         # 위 잎


func _ph_swatch(img: Image, item: Resource) -> void:
	var h: int = abs(str(item.get("id")).hash())
	var base := Color.from_hsv(fposmod(float(h % 360) / 360.0, 1.0), 0.5, 0.8, 0.97)
	img.fill(base)
	var dot := base.lightened(0.3)
	for gx in range(4, 48, 10):
		for gy in range(4, 48, 10):
			_fillr(img, gx, gy, 4, 4, dot)


func _achievement_mgr() -> Node:
	return get_node("/root/AchievementManager")

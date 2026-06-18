extends Node2D

signal order_placed(order: Dictionary)
signal left_cafe

enum State { ENTERING, WAITING, DRINKING, LEAVING }

const TYPES: Array[Dictionary] = [
	{"id": "student", "hue": 0.58, "pref": "americano"},
	{"id": "artist", "hue": 0.82, "pref": "latte"},
	{"id": "reader", "hue": 0.35, "pref": "tea"},
	{"id": "nightowl", "hue": 0.72, "pref": "mocha"},
	{"id": "sweet", "hue": 0.92, "pref": "cake"},
	{"id": "regular", "hue": 0.05, "pref": "latte"},
]

const SPRITE_W := 18
const SPRITE_H := 30

@export var walk_speed := 80.0

var customer_id: int = -1
var customer_type: Dictionary = {}
var state: State = State.ENTERING
var target_position: Vector2 = Vector2.ZERO
var current_order: Dictionary = {}
var visit_count := 0
var _type_idx := 0
var dine_in := false          # true=앉아서 마심, false=테이크아웃
var _drink_timer := 0.0

# 캐릭터 정면 스프라이트 (6종: 여3 + 남3, 타입별로 매핑)
const FRONT_TEX: Array[String] = [
	"res://assets/sprites/customer.png",
	"res://assets/sprites/customer2.png",
	"res://assets/sprites/customer3.png",
	"res://assets/sprites/customer4.png",
	"res://assets/sprites/customer5.png",
	"res://assets/sprites/customer6.png",
]
# 뒷모습 스프라이트(나갈 때) — 없으면 정면으로 자동 폴백
const BACK_TEX: Array[String] = [
	"res://assets/sprites/customer_back.png",
	"res://assets/sprites/customer2_back.png",
	"res://assets/sprites/customer3_back.png",
	"res://assets/sprites/customer4_back.png",
	"res://assets/sprites/customer5_back.png",
	"res://assets/sprites/customer6_back.png",
]
# 앉은 자세(매장 이용 시) — 없으면 정면으로 폴백
const SIT_TEX: Array[String] = [
	"res://assets/sprites/customer_sit.png",
	"res://assets/sprites/customer2_sit.png",
	"res://assets/sprites/customer3_sit.png",
	"res://assets/sprites/customer4_sit.png",
	"res://assets/sprites/customer5_sit.png",
	"res://assets/sprites/customer6_sit.png",
]

@onready var sprite: Sprite2D = $Sprite
@onready var bubble: Panel = $Bubble
@onready var order_label: Label = $Bubble/OrderText

var _order_manager: Node = null


func setup(id: int, seat_pos: Vector2, order_manager: Node, type_idx: int = -1) -> void:
	customer_id = id
	target_position = seat_pos
	_order_manager = order_manager
	position = seat_pos + Vector2(220, 0)
	state = State.ENTERING
	if type_idx < 0:
		type_idx = id % TYPES.size()
	_type_idx = type_idx
	customer_type = TYPES[type_idx]
	dine_in = randf() < 0.7      # 약 70% 매장 이용, 나머지 테이크아웃
	visit_count = int(SaveManager.data.get("customer_visits_%d" % id, 0))
	_update_visual()


var _walk_phase := 0.0
var _sprite_base_y := -20.0   # Customer.tscn 의 Sprite 기본 y (bob 이 이 값을 기준으로)

func _process(delta: float) -> void:
	var moving := false
	match state:
		State.ENTERING:
			_move_toward(target_position, delta)
			moving = true
			if position.distance_to(target_position) < 4.0:
				_arrived()
				moving = false
		State.WAITING:
			pass
		State.DRINKING:
			_drink_timer -= delta
			if _drink_timer <= 0.0:
				state = State.LEAVING
				bubble.visible = false
				_apply_texture(true)
		State.LEAVING:
			_move_toward(target_position + Vector2(320, 0), delta)
			moving = true
			if position.x > target_position.x + 300:
				left_cafe.emit()
				queue_free()
				return
	_animate_walk(delta, moving)


## 걷는 느낌: 발맞춰 통통 튀기(bob) + 살짝 갸우뚱(sway). 이동 중에만, 멈추면 부드럽게 복귀.
func _animate_walk(delta: float, moving: bool) -> void:
	if sprite == null:
		return
	if moving:
		_walk_phase += delta * 11.0
		sprite.position.y = _sprite_base_y - absf(sin(_walk_phase)) * 6.0   # base 기준 두 걸음마다 통통
		sprite.rotation = sin(_walk_phase * 0.5) * 0.05                     # 좌우로 살짝
	else:
		var t := clampf(delta * 12.0, 0.0, 1.0)
		sprite.position.y = lerpf(sprite.position.y, _sprite_base_y, t)    # base 로 복귀(아래로 안 밀림)
		sprite.rotation = lerpf(sprite.rotation, 0.0, t)


func _move_toward(dest: Vector2, delta: float) -> void:
	position = position.move_toward(dest, walk_speed * delta)


func _arrived() -> void:
	state = State.WAITING
	if _order_manager:
		var item_id: String = _order_manager.get_order_for_customer(customer_type)
		current_order = _order_manager.create_order(item_id, customer_id)
		order_label.text = current_order.get("item_name", "")
		bubble.visible = true
		order_placed.emit(current_order)


func depart_satisfied() -> void:
	if state != State.WAITING:
		return
	if customer_type.get("id") == "regular" or visit_count >= 2:
		get_node("/root/AchievementManager").record_regular()
	if _order_manager:
		_order_manager.try_give_tip(customer_id, global_position)

	if dine_in:
		# 매장 이용 — 의자에 앉아 잠시 마시다 나감
		state = State.DRINKING
		_drink_timer = randf_range(18.0, 35.0)
		order_label.text = "☕"
		bubble.visible = true
		_apply_sit()
	else:
		# 테이크아웃 — 바로 퇴장(뒷모습)
		state = State.LEAVING
		bubble.visible = false
		_apply_texture(true)


func _update_visual() -> void:
	_apply_texture(false)


func _set_sprite(paths: Array[String]) -> void:
	for path in paths:
		if path == "":
			continue
		var tex: Texture2D = load(path)
		if tex:
			sprite.texture = tex
			sprite.y_sort_enabled = true
			sprite.modulate = Color.WHITE
			var ts := tex.get_size()
			if ts.y > 0:
				var s := 104.0 / ts.y
				sprite.scale = Vector2(s, s)
			return
	_procedural_sprite()


func _apply_texture(leaving: bool) -> void:
	var idx := _type_idx % FRONT_TEX.size()
	var paths: Array[String] = []
	if leaving and idx < BACK_TEX.size():
		paths.append(BACK_TEX[idx])   # 뒷모습(나갈 때)
	paths.append(FRONT_TEX[idx])      # 폴백: 정면
	_set_sprite(paths)


func _apply_sit() -> void:
	var idx := _type_idx % FRONT_TEX.size()
	var paths: Array[String] = []
	if idx < SIT_TEX.size():
		paths.append(SIT_TEX[idx])    # 앉은 자세
	paths.append(FRONT_TEX[idx])      # 폴백: 정면
	_set_sprite(paths)


func _procedural_sprite() -> void:
	var hue: float = customer_type.get("hue", 0.5)
	var img := Image.create(SPRITE_W, SPRITE_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var hair := Color.from_hsv(hue, 0.55, 0.55)
	var skin := Color.from_hsv(0.07, 0.30, 0.97)
	var body := Color.from_hsv(hue, 0.55, 0.78)
	var arms := Color.from_hsv(hue, 0.50, 0.66)
	var legs := Color.from_hsv(hue, 0.45, 0.46)
	var shadow := Color(0, 0, 0, 0.28)
	var eye := Color(0.1, 0.08, 0.12, 0.9)

	# (x, y, width, height) 순서. 그리는 순서 = 뒤→앞
	# 바닥 그림자(발밑)
	_fill_rect(img, Rect2i(4, 28, 10, 2), shadow)
	# 다리
	_fill_rect(img, Rect2i(5, 22, 3, 7), legs)
	_fill_rect(img, Rect2i(10, 22, 3, 7), legs)
	# 팔
	_fill_rect(img, Rect2i(2, 13, 2, 8), arms)
	_fill_rect(img, Rect2i(14, 13, 2, 8), arms)
	# 몸통
	_fill_rect(img, Rect2i(4, 12, 10, 10), body)
	# 머리(피부)
	_fill_rect(img, Rect2i(5, 3, 8, 9), skin)
	# 머리카락(윗단 + 양옆)
	_fill_rect(img, Rect2i(5, 1, 8, 4), hair)
	_fill_rect(img, Rect2i(4, 2, 2, 5), hair)
	_fill_rect(img, Rect2i(12, 2, 2, 5), hair)
	# 눈
	img.set_pixel(7, 8, eye)
	img.set_pixel(11, 8, eye)

	sprite.texture = ImageTexture.create_from_image(img)
	sprite.y_sort_enabled = true
	sprite.scale = Vector2(2.4, 2.4)


func _fill_rect(img: Image, rect: Rect2i, color: Color) -> void:
	for px in range(rect.position.x, rect.position.x + rect.size.x):
		for py in range(rect.position.y, rect.position.y + rect.size.y):
			if px >= 0 and px < SPRITE_W and py >= 0 and py < SPRITE_H:
				img.set_pixel(px, py, color)
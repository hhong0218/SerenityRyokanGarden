extends Node

signal order_created(order: Dictionary)
signal order_completed(order: Dictionary)
signal tip_received(amount: int)
# 무실패 철학(틀려도 서빙됨) — 주문 실패/조리단계 기능은 미사용이라 제거함.

var MENU: Dictionary:
	get: return ThemeManager.get_menu_items() if ThemeManager else {}

const SEAT_POSITIONS: Array[Vector2] = [
	Vector2(336, 540),
	Vector2(496, 540),
	Vector2(656, 540),
	Vector2(400, 600),
	Vector2(560, 600),
	Vector2(720, 600),
]

const FLOATING_TEXT_SCENE := preload("res://scenes/FloatingText.tscn")

@export var customer_scene: PackedScene
@export var max_customers := 5
@export var spawn_interval := 7.0

var active_orders: Array[Dictionary] = []
var _order_id_counter := 0
var _customer_id_counter := 0
var _customers: Dictionary = {}
var _ambient_paused := false
var _seat_taken: Array[bool] = [false, false, false, false, false, false]

@onready var _customer_container: Node2D = $"../YSortRoot/CustomerContainer"
@onready var _reward_particle: CPUParticles2D = $"../RewardParticle"
@onready var _spawn_timer: Timer = $SpawnTimer


func _ready() -> void:
	if customer_scene == null:
		customer_scene = load("res://scenes/Customer.tscn")

	_spawn_timer.wait_time = spawn_interval
	_spawn_timer.timeout.connect(spawn_customer)
	_spawn_timer.start()
	order_completed.connect(_on_order_completed)

	spawn_customer.call_deferred()


func set_ambient_paused(paused: bool) -> void:
	_ambient_paused = paused
	if paused:
		_spawn_timer.stop()
		_clear_all_customers()
		active_orders.clear()
	else:
		_spawn_timer.start()
		spawn_customer.call_deferred()


func _clear_all_customers() -> void:
	for customer_id in _customers.keys():
		var customer: Node = _customers[customer_id]
		if is_instance_valid(customer):
			customer.queue_free()
	_customers.clear()
	for i in _seat_taken.size():
		_seat_taken[i] = false


func spawn_customer() -> void:
	if _ambient_paused:
		return
	# 빈 자리 찾기(없으면 스폰 안 함 → 좌석 겹침 방지)
	var seat_idx := -1
	for i in SEAT_POSITIONS.size():
		if not _seat_taken[i]:
			seat_idx = i
			break
	if seat_idx == -1:
		return

	_customer_id_counter += 1
	var customer_id := _customer_id_counter
	_seat_taken[seat_idx] = true

	var customer := customer_scene.instantiate()
	_customer_container.add_child(customer)
	customer.setup(customer_id, SEAT_POSITIONS[seat_idx], self, customer_id % 6)
	customer.set_meta("seat_idx", seat_idx)
	_customers[customer_id] = customer

	customer.order_placed.connect(_on_customer_order_placed)
	customer.left_cafe.connect(_on_customer_left.bind(customer_id))


func _on_customer_order_placed(order: Dictionary) -> void:
	# UI 연결은 main.gd 가 order_created 시그널로 처리 (노드 경로에 의존하지 않음)
	order_created.emit(order)


func _on_customer_left(customer_id: int) -> void:
	if _customers.has(customer_id):
		var si: int = _customers[customer_id].get_meta("seat_idx", -1)
		if si >= 0 and si < _seat_taken.size():
			_seat_taken[si] = false
	_customers.erase(customer_id)


func create_order(item_id: String, customer_id: int) -> Dictionary:
	if not MENU.has(item_id):
		item_id = get_random_menu_id()
	if not MENU.has(item_id):
		return {}

	_order_id_counter += 1
	var order := {
		"id": _order_id_counter,
		"item_id": item_id,
		"item_name": Locale.drink_name(item_id),
		"price": MENU[item_id]["price"],
		"brew_time": MENU[item_id]["brew_time"],
		"customer_id": customer_id,
		"status": "pending",
		"created_at": Time.get_ticks_msec(),
	}
	active_orders.append(order)
	return order


func complete_order(order_id: int) -> void:
	var order := _find_order(order_id)
	if order.is_empty():
		return
	order["status"] = "done"
	active_orders.erase(order)

	var customer_id: int = order["customer_id"]
	if _customers.has(customer_id):
		_customers[customer_id].depart_satisfied()

	order_completed.emit(order)
	SaveManager.record_order_completed(order["price"])
	_achievement_mgr().evaluate()


func try_give_tip(_customer_id: int, world_pos: Vector2) -> void:
	if randf() > 0.25:
		return
	var tip := randi_range(1, 5)
	SaveManager.add_coins(tip, "tip")
	tip_received.emit(tip)
	_achievement_mgr().record_tip()
	var floater := FLOATING_TEXT_SCENE.instantiate()
	floater.position = world_pos + Vector2(0, -24)
	get_node("../YSortRoot").add_child(floater)  # 트리에 먼저 추가해야 @onready label 이 살아있음
	floater.show_text(Locale.t("TIP") % tip)


func _on_order_completed(_order: Dictionary) -> void:
	if _reward_particle:
		_reward_particle.restart()
		_reward_particle.emitting = true


func get_order_for_customer(customer_type: Dictionary) -> String:
	var pref: String = customer_type.get("pref", "")
	if SaveManager.is_menu_unlocked(pref) and MENU.has(pref):
		if randf() < 0.65:
			return pref
	return get_random_menu_id()


func get_random_menu_id() -> String:
	var keys: Array[String] = []
	for key in MENU:
		if SaveManager.is_menu_unlocked(key):
			keys.append(key)
	if keys.is_empty():
		return ThemeManager.get_starter_menu_ids()[0] if ThemeManager else "americano"
	return keys[randi() % keys.size()]


func get_menu_items() -> Dictionary:
	return MENU


func _find_order(order_id: int) -> Dictionary:
	for order in active_orders:
		if order["id"] == order_id:
			return order
	return {}


func _achievement_mgr() -> Node:
	return get_node("/root/AchievementManager")
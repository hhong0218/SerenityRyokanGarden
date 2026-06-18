extends Control
## 주문 큐(FIFO). "조리하기" → 브루 모달 열기. 모달이 서빙하면 served() 로 다음 주문.

signal cook_requested(order: Dictionary)

@onready var title_label: Label = $OrderPanel/VBox/Title
@onready var item_label: Label = $OrderPanel/VBox/ItemLabel
@onready var brew_btn: Button = $OrderPanel/VBox/BrewBtn
@onready var brew_bar: ProgressBar = $OrderPanel/VBox/BrewBar

var _queue: Array[Dictionary] = []
var _current_order: Dictionary = {}


func _ready() -> void:
	brew_btn.pressed.connect(_on_cook)
	brew_bar.visible = false
	brew_btn.text = Locale.t("BTN_COOK")
	Locale.locale_changed.connect(_on_locale)
	_show_front()


func _on_locale() -> void:
	brew_btn.text = Locale.t("BTN_COOK")
	_show_front()


## OrderManager.order_created 시그널로 호출 — 큐에 적재
func show_order(order: Dictionary) -> void:
	_queue.append(order)
	_show_front()


## 브루 모달이 서빙 완료 후 호출 — 현재 주문 제거하고 다음 표시
func served() -> void:
	if not _queue.is_empty():
		_queue.pop_front()
	_show_front()


func clear_queue() -> void:
	_queue.clear()
	_current_order = {}
	_show_front()


func _show_front() -> void:
	if _queue.is_empty():
		_current_order = {}
		item_label.text = Locale.t("ORDER_WAIT_CUSTOMER")
		brew_btn.disabled = true
		_update_title()
		return
	_current_order = _queue[0]
	item_label.text = Locale.t("ORDER_LABEL") % Locale.drink_name(str(_current_order.get("item_id", "")))
	brew_btn.disabled = false
	_update_title()


func _update_title() -> void:
	if _queue.size() > 1:
		title_label.text = Locale.t("ORDER_TITLE_N") % _queue.size()
	else:
		title_label.text = Locale.t("ORDER_TITLE")


func _on_cook() -> void:
	if _current_order.is_empty():
		return
	cook_requested.emit(_current_order)

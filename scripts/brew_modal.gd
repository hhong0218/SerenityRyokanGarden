extends Control
## 코지 레시피 조합(무실패). 카테고리별 재료 1개씩 골라 컵 완성 → 서빙.
## 레시피 일치 = 퍼펙트(보너스 코인), 틀려도 그냥 서빙(벌점 없음).

@onready var drink_label: Label = $Panel/Margin/VBox/DrinkLabel
@onready var hint_label: Label = $Panel/Margin/VBox/Hint
@onready var rows_box: VBoxContainer = $Panel/Margin/VBox/Rows
@onready var cup_label: Label = $Panel/Margin/VBox/CupPreview
@onready var serve_btn: Button = $Panel/Margin/VBox/ButtonRow/ServeBtn
@onready var close_btn: Button = $Panel/Margin/VBox/ButtonRow/CloseBtn

var _order: Dictionary = {}
var _selection: Dictionary = {}      # category -> ingredient id
var _cat_buttons: Dictionary = {}    # category -> { ing_id: Button }
var _order_manager: Node = null
var _order_ui: Node = null


func _ready() -> void:
	hide()
	serve_btn.pressed.connect(_on_serve)
	close_btn.pressed.connect(hide)
	_apply_locale()
	Locale.locale_changed.connect(_apply_locale)


func _apply_locale() -> void:
	hint_label.text = Locale.t("BREW_HINT")
	serve_btn.text = Locale.t("BTN_SERVE")
	close_btn.text = Locale.t("BTN_CLOSE")
	if visible and not _order.is_empty():
		_build_rows()
		_update_cup()


func setup(order_manager: Node, order_ui: Node) -> void:
	_order_manager = order_manager
	_order_ui = order_ui


func open_for(order: Dictionary) -> void:
	if order.is_empty():
		return
	_order = order
	_selection.clear()
	_build_rows()
	_update_cup()
	show()


func _build_rows() -> void:
	for c in rows_box.get_children():
		c.queue_free()
	_cat_buttons.clear()
	drink_label.text = Locale.t("ORDER_LABEL") % Locale.drink_name(str(_order.get("item_id", "")))

	for cat in RecipeBook.CATEGORIES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		var lbl := Label.new()
		lbl.text = RecipeBook.category_label(cat)
		lbl.custom_minimum_size = Vector2(96, 0)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 1.0))
		row.add_child(lbl)

		var map: Dictionary = {}
		for ing in RecipeBook.ingredients_in(cat):
			var unlocked := RecipeBook.is_unlocked(ing)
			var nm: String = RecipeBook.ingredient_name(ing)
			var b := Button.new()
			b.toggle_mode = true
			b.clip_text = false
			b.add_theme_font_size_override("font_size", 15)
			b.text = nm if unlocked else "🔒 " + nm
			b.custom_minimum_size = Vector2(nm.length() * 13 + 56, 40)
			b.disabled = not unlocked
			_style_ing_button(b)
			b.pressed.connect(_on_pick.bind(cat, ing))
			row.add_child(b)
			map[ing] = b
		_cat_buttons[cat] = map
		rows_box.add_child(row)


## 재료 버튼 스타일 — 선택(pressed)은 밝은 네온 민트로 또렷하게, 미선택은 차분하게
func _style_ing_button(b: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.17, 0.15, 0.24, 0.92)
	normal.border_color = Color(0.45, 0.40, 0.60)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(9)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 6
	normal.content_margin_bottom = 6

	var hover := normal.duplicate()
	hover.bg_color = Color(0.24, 0.21, 0.32, 0.95)
	hover.border_color = Color(0.7, 0.6, 0.9)

	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.46, 0.92, 0.62)        # 선택됨 — 밝은 민트
	pressed.border_color = Color(0.85, 1.0, 0.9)
	pressed.set_border_width_all(2)

	var disabled := normal.duplicate()
	disabled.bg_color = Color(0.10, 0.10, 0.14, 0.7)
	disabled.border_color = Color(0.28, 0.26, 0.36)

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_color_override("font_color", Color(0.92, 0.90, 0.97))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(0.06, 0.12, 0.08))
	b.add_theme_color_override("font_hover_pressed_color", Color(0.06, 0.12, 0.08))
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.48, 0.6))


func _on_pick(cat: String, ing: String) -> void:
	_selection[cat] = ing
	# 같은 카테고리에서 하나만 선택되게 토글 정리
	var map: Dictionary = _cat_buttons.get(cat, {})
	for other in map:
		map[other].button_pressed = (other == ing)
	_update_cup()


func _update_cup() -> void:
	var parts: Array = []
	for cat in RecipeBook.CATEGORIES:
		if _selection.has(cat):
			parts.append(RecipeBook.ingredient_name(_selection[cat]))
	if parts.is_empty():
		cup_label.text = Locale.t("BREW_PICK")
	else:
		cup_label.text = "🥤 " + " + ".join(parts)
	serve_btn.disabled = _selection.size() < RecipeBook.CATEGORIES.size()


func _on_serve() -> void:
	if _order.is_empty():
		hide()
		return
	var drink_id := str(_order.get("item_id", ""))
	var perfect := RecipeBook.is_perfect(drink_id, _selection)
	var oid: int = int(_order.get("id", -1))
	var price: int = int(_order.get("price", 10))

	# 주문 완료 처리 후 모달부터 닫는다
	if _order_manager and _order_manager.has_method("complete_order"):
		_order_manager.complete_order(oid)
	if _order_ui and _order_ui.has_method("served"):
		_order_ui.served()
	_order = {}
	hide()

	# 모달이 닫힌 뒤 잠깐 텀을 두고 완료 연출이 또렷하게 보이도록
	await get_tree().create_timer(0.25).timeout
	if perfect:
		var bonus: int = int(round(float(price) * 0.5))
		SaveManager.add_coins(bonus, "perfect")
		_floater(Locale.t("PERFECT") % bonus, Color(1, 0.9, 0.5))
	else:
		_floater(Locale.t("SERVED"), Color(0.8, 0.9, 1.0))


func _floater(text: String, color: Color) -> void:
	var root := get_node_or_null("/root/Main/YSortRoot")
	if root == null:
		return
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 300)
	root.add_child(floater)
	floater.show_text(text, color)

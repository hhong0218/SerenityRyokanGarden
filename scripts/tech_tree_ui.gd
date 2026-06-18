extends Control
## 분기형 브루잉 테크트리 패널. 4분기를 열(column)로, 노드를 스타일 카드로 쌓고
## 선행→후행을 연결선으로 잇는다. 골드로 해금. (TechTree 데이터 / SaveManager 상태)

const CARD_SIZE := Vector2(202, 56)
const COL_SEP := 18
const CARD_SEP := 9

# 분기별 강조색 (헤더 + 잠금 카드 테두리 톤)
const BRANCH_TINT := {
	"espresso": Color(0.92, 0.66, 0.38),
	"tea":      Color(0.55, 0.84, 0.58),
	"neon":     Color(0.97, 0.5, 0.83),
	"mood":     Color(0.6, 0.65, 0.98),
}

@onready var title_label: Label = $Panel/Margin/VBox/Title
@onready var subtitle_label: Label = $Panel/Margin/VBox/Subtitle
@onready var gold_label: Label = $Panel/Margin/VBox/GoldLabel
@onready var scroll: ScrollContainer = $Panel/Margin/VBox/Scroll
@onready var close_btn: Button = $Panel/Margin/VBox/CloseBtn

var _graph: Control = null
var _connectors: Control = null
var _columns: HBoxContainer = null
var _cards: Dictionary = {}   # node_id -> Button


func _ready() -> void:
	hide()
	close_btn.pressed.connect(hide)
	SaveManager.tech_changed.connect(_on_changed)
	SaveManager.coins_changed.connect(func(_c): _on_changed())
	Locale.locale_changed.connect(_on_changed)
	ThemeManager.theme_changed.connect(func(_t): _on_changed())
	_apply_static_text()


func rebuild() -> void:
	if visible:
		_build()


func _apply_static_text() -> void:
	title_label.text = Locale.t("TT_TITLE")
	subtitle_label.text = Locale.t("TT_SUBTITLE")
	close_btn.text = Locale.t("BTN_CLOSE")


func open_panel() -> void:
	show()
	_build()


func _on_changed() -> void:
	if visible:
		_apply_static_text()
		_build()


func _build() -> void:
	_cards.clear()
	for c in scroll.get_children():
		c.queue_free()

	gold_label.text = Locale.t("TT_GOLD") % [SaveManager.get_coins(), _unlocked_count()]

	_graph = Control.new()
	scroll.add_child(_graph)

	# 연결선 레이어 (카드 뒤). draw 시그널로 직접 그린다.
	_connectors = Control.new()
	_connectors.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_graph.add_child(_connectors)
	_connectors.draw.connect(_draw_connectors)

	_columns = HBoxContainer.new()
	_columns.add_theme_constant_override("separation", COL_SEP)
	_graph.add_child(_columns)

	for branch in TechTree.branch_ids():
		_columns.add_child(_make_branch_column(branch))

	await get_tree().process_frame
	if not is_instance_valid(_graph):
		return
	var sz: Vector2 = _columns.get_combined_minimum_size()
	_graph.custom_minimum_size = sz
	_connectors.size = sz
	_connectors.queue_redraw()


func _make_branch_column(branch: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", CARD_SEP)

	var tint: Color = BRANCH_TINT.get(branch, Color(0.7, 0.7, 0.8))
	var info: Dictionary = TechTree.BRANCHES[branch]

	# 헤더 카드 (분기색 배경)
	var header := Label.new()
	header.text = "%s %s" % [info.get("icon", ""), TechTree.branch_name(branch)]
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.custom_minimum_size = Vector2(CARD_SIZE.x, 34)
	header.add_theme_font_size_override("font_size", 15)
	header.add_theme_color_override("font_color", Color(0.08, 0.06, 0.12))
	var hbg := StyleBoxFlat.new()
	hbg.bg_color = tint
	hbg.set_corner_radius_all(8)
	hbg.content_margin_left = 6
	hbg.content_margin_right = 6
	header.add_theme_stylebox_override("normal", hbg)
	col.add_child(header)

	for node_id in TechTree.nodes_in_branch(branch):
		var card := _make_card(node_id, tint)
		_cards[node_id] = card
		col.add_child(card)
	return col


func _make_card(node_id: String, tint: Color) -> Button:
	var cost: int = TechTree.node_cost(node_id)
	var nm: String = TechTree.node_name(node_id)

	var b := Button.new()
	b.custom_minimum_size = CARD_SIZE
	b.clip_text = false
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.add_theme_font_size_override("font_size", 13)

	var bg := Color(0.13, 0.12, 0.18)      # 기본 카드 바탕
	var border := tint
	var border_w := 2
	var text_col := Color(0.92, 0.9, 0.96)
	var status := ""

	if SaveManager.is_node_unlocked(node_id):
		bg = Color(0.13, 0.26, 0.18)
		border = Color(0.42, 0.92, 0.58)
		text_col = Color(0.78, 1.0, 0.85)
		status = "✓ " + Locale.t("TT_UNLOCKED")
	elif TechTree.prereqs_met(node_id):
		if SaveManager.get_coins() >= cost:
			bg = Color(0.24, 0.2, 0.1)
			border = Color(1.0, 0.85, 0.4)
			border_w = 3                      # 해금 가능 — 강조
			text_col = Color(1.0, 0.95, 0.7)
			status = "💰 %d" % cost
			b.pressed.connect(_on_node_pressed.bind(node_id))
		else:
			bg = Color(0.16, 0.15, 0.2)
			border = Color(0.6, 0.55, 0.42)
			text_col = Color(0.82, 0.78, 0.6)
			status = "💰 %d · %s" % [cost, Locale.t("TT_NEED_GOLD")]
			b.disabled = true
	else:
		bg = Color(0.1, 0.1, 0.14)
		border = Color(0.34, 0.32, 0.42)
		text_col = Color(0.55, 0.53, 0.64)
		status = "🔒 💰 %d" % cost
		b.disabled = true

	b.text = "%s\n%s" % [nm, status]
	_style_card(b, bg, border, border_w)
	b.add_theme_color_override("font_color", text_col)
	b.add_theme_color_override("font_hover_color", text_col)
	b.add_theme_color_override("font_pressed_color", text_col)
	b.add_theme_color_override("font_disabled_color", text_col)
	b.add_theme_color_override("font_focus_color", text_col)
	return b


## 카드 버튼에 동일 스타일박스를 모든 상태 슬롯에 적용 (상태색은 코드로 분기)
func _style_card(b: Button, bg: Color, border: Color, border_w: int) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		if state == "hover":
			sb.bg_color = bg.lightened(0.08)
		sb.border_color = border
		sb.set_border_width_all(border_w)
		sb.set_corner_radius_all(9)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(state, sb)


func _on_node_pressed(node_id: String) -> void:
	if SaveManager.unlock_tech_node(node_id):
		_floater(Locale.t("TT_UNLOCK_FLOAT") % TechTree.node_name(node_id), Color(1, 0.9, 0.55))
	# tech_changed → _on_changed 로 자동 리빌드


func _draw_connectors() -> void:
	var inv := _connectors.get_global_transform().affine_inverse()
	for node_id in _cards:
		var to_card: Button = _cards.get(node_id)
		if not is_instance_valid(to_card):
			continue
		for req in TechTree.node(node_id).get("requires", []):
			var from_card: Button = _cards.get(req)
			if not is_instance_valid(from_card):
				continue
			var a: Vector2 = inv * (from_card.global_position + Vector2(from_card.size.x * 0.5, from_card.size.y))
			var b: Vector2 = inv * (to_card.global_position + Vector2(to_card.size.x * 0.5, 0))
			var done := SaveManager.is_node_unlocked(node_id)
			var col := Color(0.5, 1.0, 0.7, 0.55) if done else Color(0.55, 0.5, 0.8, 0.4)
			# 살짝 꺾인 연결선 (수직→수평→수직)
			var mid_y := (a.y + b.y) * 0.5
			_connectors.draw_line(a, Vector2(a.x, mid_y), col, 2.0)
			_connectors.draw_line(Vector2(a.x, mid_y), Vector2(b.x, mid_y), col, 2.0)
			_connectors.draw_line(Vector2(b.x, mid_y), b, col, 2.0)


func _unlocked_count() -> int:
	var c := 0
	for id in TechTree.NODES:
		if SaveManager.is_node_unlocked(id):
			c += 1
	return c


func _floater(text: String, color: Color) -> void:
	var root := get_node_or_null("/root/Main/YSortRoot")
	if root == null:
		return
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 300)
	root.add_child(floater)
	floater.show_text(text, color)

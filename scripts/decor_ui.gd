extends Control

signal closed

@onready var title_label: Label = $Panel/Margin/VBox/Title
@onready var category_tabs: TabBar = $Panel/Margin/VBox/CategoryTabs
@onready var item_grid: GridContainer = $Panel/Margin/VBox/Scroll/ItemGrid
@onready var info_label: Label = $Panel/Margin/VBox/InfoLabel
@onready var place_btn: Button = $Panel/Margin/VBox/ActionRow/PlaceBtn
@onready var remove_btn: Button = $Panel/Margin/VBox/ActionRow/RemoveBtn
@onready var clear_all_btn: Button = $Panel/Margin/VBox/ActionRow/ClearAllBtn
@onready var reward_btn: Button = $Panel/Margin/VBox/ActionRow/RewardBtn
@onready var premium_btn: Button = $Panel/Margin/VBox/PremiumBtn
@onready var close_btn: Button = $Panel/Margin/VBox/CloseBtn

var _selected_item: Resource = null
var _decor_manager: Node = null


func _ready() -> void:
	hide()
	category_tabs.tab_changed.connect(_on_tab_changed)
	place_btn.pressed.connect(_on_place_pressed)
	remove_btn.pressed.connect(_on_remove_pressed)
	clear_all_btn.pressed.connect(_on_clear_all_pressed)
	reward_btn.pressed.connect(_on_reward_pressed)
	premium_btn.pressed.connect(_on_premium_pressed)
	close_btn.pressed.connect(close_panel)
	SaveManager.coins_changed.connect(func(_c): _refresh_grid())
	SaveManager.level_changed.connect(func(_l): _refresh_grid())
	SaveManager.decor_changed.connect(_refresh_grid)   # 리딤/보상 해금 즉시 반영
	SaveManager.tech_changed.connect(_on_tech_changed)
	_apply_locale()
	Locale.locale_changed.connect(_apply_locale)


## 테크트리에서 뭔가 해금되면 (패널 열려있든 닫혀있든) 뱃지 갱신
func _on_tech_changed() -> void:
	if visible:
		_refresh_grid()
		_refresh_badges()


func _apply_locale() -> void:
	title_label.text = Locale.t("DECOR_TITLE")
	place_btn.text = Locale.t("BTN_PLACE")
	remove_btn.text = Locale.t("BTN_REMOVE")
	clear_all_btn.text = Locale.t("BTN_REMOVE_ALL")
	reward_btn.text = Locale.t("BTN_REWARD_AD")
	premium_btn.text = Locale.t("BTN_PREMIUM_PACK")
	close_btn.text = Locale.t("BTN_CLOSE")
	_build_tabs()
	if visible:
		_refresh_grid()


func bind_manager(manager: Node) -> void:
	_decor_manager = manager


func open_panel() -> void:
	show()
	_refresh_grid()
	_view_current_category()
	call_deferred("_refresh_badges")


func close_panel() -> void:
	hide()
	if _decor_manager and _decor_manager.has_method("cancel_placement"):
		_decor_manager.cancel_placement()
	closed.emit()


func _build_tabs() -> void:
	while category_tabs.tab_count > 0:
		category_tabs.remove_tab(0)
	for cat in DecorCatalog.CATEGORIES:
		category_tabs.add_tab(Locale.t("CAT_" + cat))


func _on_tab_changed(tab: int) -> void:
	_selected_item = null
	_refresh_grid()
	_view_current_category()
	_refresh_badges()


## 현재 보고 있는 탭의 신규 데코를 '본 것'으로 표시 → 그 탭 뱃지 사라짐
func _view_current_category() -> void:
	var idx := category_tabs.current_tab
	if idx < 0 or idx >= DecorCatalog.CATEGORIES.size():
		return
	var cat: String = DecorCatalog.CATEGORIES[idx]
	for item in DecorCatalog.get_category_items(cat):
		var id := str(item.get("id"))
		if SaveManager.is_decor_new(id):
			SaveManager.mark_decor_seen(id)


## 탭 위에 신규 해금 개수 빨간 뱃지 표시
func _refresh_badges() -> void:
	for c in category_tabs.get_children():
		if c.is_in_group("tab_badge"):
			c.queue_free()
	for i in DecorCatalog.CATEGORIES.size():
		if i >= category_tabs.tab_count:
			continue   # 탭이 아직 다 안 만들어진 시점(빌드 중) 보호
		var cat: String = DecorCatalog.CATEGORIES[i]
		var n := 0
		for item in DecorCatalog.get_category_items(cat):
			if SaveManager.is_decor_new(str(item.get("id"))):
				n += 1
		if n <= 0:
			continue
		var rect := category_tabs.get_tab_rect(i)
		var badge := _make_badge(n)
		category_tabs.add_child(badge)
		badge.position = rect.position + Vector2(rect.size.x - 19, -4)


func _make_badge(n: int) -> Label:
	var lbl := Label.new()
	lbl.add_to_group("tab_badge")
	lbl.text = str(n)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 20
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(18, 16)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(1, 1, 1))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.92, 0.18, 0.28)   # 빨강
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	lbl.add_theme_stylebox_override("normal", sb)
	return lbl


func _refresh_grid() -> void:
	for child in item_grid.get_children():
		child.queue_free()
	var cat_idx := category_tabs.current_tab
	if cat_idx < 0 or cat_idx >= DecorCatalog.CATEGORIES.size():
		return
	var cat: String = DecorCatalog.CATEGORIES[cat_idx]
	for item in DecorCatalog.get_category_items(cat):
		var id := str(item.get("id"))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(112, 108)
		btn.clip_text = false
		btn.add_theme_font_size_override("font_size", 11)
		btn.text = "%s\n%s" % [Locale.decor_name(id), _status_tag(item)]
		# 스프라이트 썸네일 (있으면 아이콘으로 — 해금 전에도 어떤 아이템인지 보임)
		var tex_path := "res://assets/sprites/decor/%s.png" % id
		if ResourceLoader.exists(tex_path):
			btn.icon = load(tex_path)
			btn.expand_icon = true
			btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if not SaveManager.owns_decor(id):
			btn.modulate = Color(1, 1, 1, 0.62)   # 미소유/잠금은 흐리게
		btn.pressed.connect(_on_item_selected.bind(item))
		item_grid.add_child(btn)
	_update_info()


## 그리드 카드 하단 상태 태그 (소유✓ / 프리미엄✨ / 리워드🎬 / 잠김🔬)
func _status_tag(item: Resource) -> String:
	if SaveManager.owns_decor(str(item.get("id"))):
		return "✓"
	if item.get("is_premium"):
		return "✨"
	if item.get("reward_ad_unlock"):
		return "🎬"
	return Locale.t("DECOR_TAG_LOCKED")


func _on_item_selected(item: Resource) -> void:
	_selected_item = item
	_update_info()


func _update_info() -> void:
	if _selected_item == null:
		info_label.text = Locale.t("DECOR_SELECT_ITEM") % [
			SaveManager.get_coins(), SaveManager.get_cafe_level(),
		]
		return
	var item := _selected_item
	var owned := SaveManager.owns_decor(str(item.get("id")))
	var status := ""
	if owned:
		status = Locale.t("DECOR_OWNED")
	elif item.get("is_premium"):
		status = Locale.t("DECOR_NOT_OWNED") + Locale.t("DECOR_PREMIUM_TAG")
	else:
		status = Locale.t("DECOR_TAG_LOCKED")
	info_label.text = "%s · %s\n%s" % [
		Locale.decor_name(str(item.get("id"))), status, item.get("texture_hint"),
	]
	reward_btn.visible = item.get("reward_ad_unlock") and not owned


func _on_place_pressed() -> void:
	if _selected_item == null or _decor_manager == null:
		return
	# 미소유 = 배치 불가. 프리미엄은 결제 패널로, 그 외는 테크트리 안내.
	if not SaveManager.owns_decor(str(_selected_item.get("id"))):
		if _selected_item.get("is_premium"):
			_on_premium_pressed()
		else:
			_decor_manager._feedback(Locale.t("DECOR_NEED_UNLOCK"))
		return
	_decor_manager.start_placement(_selected_item)
	# 패널만 숨겨 바닥을 클릭해 배치 (cancel 아님 — 고스트/배치 유지)
	hide()


func _on_remove_pressed() -> void:
	if _decor_manager and _decor_manager.has_method("start_removal"):
		_decor_manager.start_removal()
		hide()   # 패널 숨겨 바닥의 가구를 클릭해 철거


func _on_clear_all_pressed() -> void:
	if _decor_manager and _decor_manager.has_method("clear_all_decor"):
		_decor_manager.clear_all_decor()


func _on_reward_pressed() -> void:
	if _selected_item == null:
		return
	AdManager.show_rewarded_ad(str(_selected_item.get("id")), func(_ok): _refresh_grid())


func _on_premium_pressed() -> void:
	var panel := get_tree().get_first_node_in_group("support_panel")
	if panel and panel.has_method("open_premium"):
		panel.open_premium()

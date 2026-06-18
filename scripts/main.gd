extends Node2D

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var camera: Camera2D = $Camera2D
@onready var cafe_bg: Node2D = $ThemeBackground
@onready var decor_placed: Node2D = $YSortRoot/DecorPlaced
@onready var decor_manager: Node2D = $DecorManager
@onready var decor_ghost: Sprite2D = $DecorManager/Ghost
@onready var time_label: Label = $CanvasLayer/UI/TopBar/TimeLabel
@onready var coin_label: Label = $CanvasLayer/UI/TopBar/CoinLabel
@onready var level_label: Label = $CanvasLayer/UI/TopBar/LevelLabel
@onready var music_player: Control = $CanvasLayer/UI/MusicPlayer
@onready var order_ui: Control = $CanvasLayer/UI/LeftColumn/OrderUI
@onready var payment_panel: Control = $CanvasLayer/UI/LeftColumn/PaymentPanel
@onready var left_column: VBoxContainer = $CanvasLayer/UI/LeftColumn
@onready var decor_ui: Control = $CanvasLayer/UI/DecorUI
@onready var collection_ui: Control = $CanvasLayer/UI/CollectionUI
@onready var brew_modal: Control = $CanvasLayer/UI/BrewModal
@onready var tech_tree_ui: Control = $CanvasLayer/UI/TechTreeUI
@onready var ambient_toggle: Button = $CanvasLayer/UI/LeftColumn/LeftBar/AmbientToggle
@onready var decor_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/DecorBtn
@onready var collection_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/CollectionBtn
@onready var tech_tree_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/TechTreeBtn
@onready var ad_banner: PanelContainer = $CanvasLayer/UI/AdBanner
@onready var ad_toggle: CheckButton = $CanvasLayer/UI/AdBanner/HBox/AdToggle
@onready var reward_ad_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/RewardAdBtn
@onready var invite_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/InviteBtn
@onready var snapshot_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/SnapshotBtn
@onready var language_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/LanguageBtn
@onready var theme_btn: Button = $CanvasLayer/UI/LeftColumn/LeftBar/ThemeBtn
@onready var ui_root: Control = $CanvasLayer/UI
@onready var ad_label: Label = $CanvasLayer/UI/AdBanner/HBox/AdLabel

var _lang_popup: PopupMenu = null
var _theme_popup: PopupMenu = null
@onready var day_cycle: Timer = $DayCycle
@onready var order_manager: Node = $OrderManager
@onready var customer_container: Node2D = $YSortRoot/CustomerContainer
@onready var reward_particle: CPUParticles2D = $RewardParticle

var hour := 20
var ambient_mode := false


## F11 / F = 전체화면 토글 (데스크톱·웹 공용). aspect=expand 라 화면 꽉 채워 스케일됨.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _ready() -> void:
	decor_manager.decor_root = decor_placed
	decor_manager.ghost = decor_ghost
	if decor_ui.has_method("bind_manager"):
		decor_ui.bind_manager(decor_manager)

	# 주문 → 큐 적재(시그널) + 조리 모달 연결
	order_manager.order_created.connect(order_ui.show_order)
	brew_modal.setup(order_manager, order_ui)
	order_ui.cook_requested.connect(_open_brew)

	load_music()
	_update_hud()
	_apply_time_of_day()
	day_cycle.timeout.connect(_on_day_cycle_timeout)
	ambient_toggle.pressed.connect(_toggle_ambient_mode)
	# 모달 상호배타 — 하나 열면 다른 하나 닫아 겹침 방지
	decor_btn.pressed.connect(_open_decor)
	collection_btn.pressed.connect(_open_collection)
	tech_tree_btn.pressed.connect(_open_techtree)
	invite_btn.pressed.connect(_on_invite)
	reward_ad_btn.pressed.connect(_on_reward_ad)
	ad_toggle.toggled.connect(_on_ad_toggle)

	snapshot_btn.pressed.connect(_on_snapshot)
	_setup_language_menu()
	_setup_theme_menu()
	language_btn.pressed.connect(_open_language_menu)
	theme_btn.pressed.connect(_open_theme_menu)
	ThemeManager.theme_changed.connect(_on_theme_changed)
	_apply_locale_texts()
	Locale.locale_changed.connect(_apply_locale_texts)
	SaveManager.tech_changed.connect(_update_decor_badge)
	SaveManager.decor_changed.connect(_update_decor_badge)
	SaveManager.seen_changed.connect(_update_decor_badge)

	SaveManager.coins_changed.connect(func(_c): _update_hud())
	SaveManager.level_changed.connect(_on_level_up)

	ambient_mode = SaveManager.is_ambient_mode()
	ad_toggle.button_pressed = SaveManager.are_ads_enabled()
	_apply_ambient_mode()
	_achievement_mgr().evaluate()


func _setup_language_menu() -> void:
	_lang_popup = PopupMenu.new()
	for i in Locale.LOCALES.size():
		_lang_popup.add_item(str(Locale.LOCALES[i]["label"]), i)
	_lang_popup.id_pressed.connect(_on_language_chosen)
	add_child(_lang_popup)


func _open_language_menu() -> void:
	_lang_popup.position = Vector2i(get_window().get_mouse_position()) + get_window().position
	_lang_popup.reset_size()
	_lang_popup.popup()


func _on_language_chosen(id: int) -> void:
	if id >= 0 and id < Locale.LOCALES.size():
		Locale.set_locale(str(Locale.LOCALES[id]["code"]))


func _setup_theme_menu() -> void:
	_theme_popup = PopupMenu.new()
	_theme_popup.add_item(Locale.t("THEME_JAPANESE_RYOKAN"), 0)
	_theme_popup.add_item(Locale.t("THEME_CYBERPUNK"), 1)
	_theme_popup.id_pressed.connect(_on_theme_chosen)
	add_child(_theme_popup)
	Locale.locale_changed.connect(func(): _rebuild_theme_menu())


func _rebuild_theme_menu() -> void:
	if _theme_popup == null:
		return
	_theme_popup.clear()
	_theme_popup.add_item(Locale.t("THEME_JAPANESE_RYOKAN"), 0)
	_theme_popup.add_item(Locale.t("THEME_CYBERPUNK"), 1)


func _open_theme_menu() -> void:
	_theme_popup.position = Vector2i(get_window().get_mouse_position()) + get_window().position
	_theme_popup.reset_size()
	_theme_popup.popup()


func _on_theme_chosen(id: int) -> void:
	var theme_id := ThemeManager.THEME_JAPANESE_RYOKAN if id == 0 else ThemeManager.THEME_CYBERPUNK
	if ThemeManager.set_theme(theme_id):
		_on_theme_changed(theme_id)


func _on_theme_changed(_theme_id: String) -> void:
	if decor_manager.has_method("reload_from_save"):
		decor_manager.reload_from_save()
	elif decor_manager.has_method("load_from_save"):
		decor_manager.load_from_save()
	if cafe_bg and cafe_bg.has_method("apply_surfaces"):
		cafe_bg.apply_surfaces()
	if tech_tree_ui.has_method("rebuild"):
		tech_tree_ui.rebuild()
	elif tech_tree_ui.has_method("open_panel"):
		if tech_tree_ui.visible:
			tech_tree_ui.open_panel()
	_update_hud()
	_apply_locale_texts()
	if music_player.has_method("play_current"):
		music_player.play_current()


## 정적 버튼/라벨 텍스트를 현재 언어로 적용 (locale_changed 시 재호출)
func _apply_locale_texts() -> void:
	_update_decor_badge()
	collection_btn.text = Locale.t("BTN_COLLECTION")
	tech_tree_btn.text = Locale.t("BTN_TECHTREE")
	reward_ad_btn.text = Locale.t("BTN_REWARD_AD")
	invite_btn.text = Locale.t("BTN_INVITE")
	snapshot_btn.text = Locale.t("BTN_SNAPSHOT")
	language_btn.text = Locale.t("BTN_LANGUAGE")
	theme_btn.text = Locale.t("BTN_THEME")
	ad_label.text = Locale.t("AD_BANNER")
	ad_toggle.text = Locale.t("AD_TOGGLE")
	_apply_ambient_toggle_text()


func load_music() -> void:
	if music_player.has_method("play_current"):
		music_player.play_current()


func _toggle_ambient_mode() -> void:
	ambient_mode = not ambient_mode
	SaveManager.set_ambient_mode(ambient_mode)
	_apply_ambient_mode()


func _apply_ambient_mode() -> void:
	var gameplay := not ambient_mode
	order_ui.visible = gameplay
	payment_panel.visible = gameplay
	if ambient_mode:
		decor_ui.hide()
		collection_ui.hide()
		brew_modal.hide()
		tech_tree_ui.hide()
	customer_container.visible = gameplay
	decor_btn.visible = gameplay
	collection_btn.visible = gameplay
	tech_tree_btn.visible = gameplay
	reward_ad_btn.visible = gameplay
	invite_btn.visible = gameplay
	snapshot_btn.visible = gameplay
	reward_particle.emitting = false
	_update_ad_banner()

	if order_manager.has_method("set_ambient_paused"):
		order_manager.set_ambient_paused(ambient_mode)
	if ambient_mode and order_ui.has_method("clear_queue"):
		order_ui.clear_queue()

	_apply_ambient_toggle_text()


func _apply_ambient_toggle_text() -> void:
	ambient_toggle.text = Locale.t("AMBIENT_ON") if ambient_mode else Locale.t("AMBIENT_OFF")


## 꾸미기 버튼에 신규 해금 데코 수 뱃지 (🔴N)
func _update_decor_badge() -> void:
	var n := SaveManager.new_decor_count()
	decor_btn.text = Locale.t("BTN_DECOR") + ("  🔴%d" % n if n > 0 else "")


func _update_ad_banner() -> void:
	var show_banner := AdManager.should_show_banner()
	ad_banner.visible = show_banner and not ambient_mode


func _on_ad_toggle(enabled: bool) -> void:
	SaveManager.set_ads_enabled(enabled)
	_update_ad_banner()


func _open_brew(order: Dictionary) -> void:
	collection_ui.hide()
	tech_tree_ui.hide()
	if decor_ui.has_method("close_panel"):
		decor_ui.close_panel()
	brew_modal.open_for(order)


func _open_decor() -> void:
	collection_ui.hide()
	tech_tree_ui.hide()
	brew_modal.hide()
	decor_ui.open_panel()


func _open_collection() -> void:
	if decor_ui.has_method("close_panel"):
		decor_ui.close_panel()
	else:
		decor_ui.hide()
	brew_modal.hide()
	tech_tree_ui.hide()
	collection_ui.open_panel()


func _open_techtree() -> void:
	if decor_ui.has_method("close_panel"):
		decor_ui.close_panel()
	else:
		decor_ui.hide()
	collection_ui.hide()
	brew_modal.hide()
	tech_tree_ui.open_panel()


## 카페 스냅샷 — UI 숨기고 카페 화면 캡처 → 웹은 PNG 다운로드, 데스크톱은 user:// 저장.
## 공유 캡션은 클립보드로 복사(바이럴 훅).
func _on_snapshot() -> void:
	# 패널/오버레이 잠깐 숨겨 깔끔한 카페 샷
	var panels := [decor_ui, collection_ui, tech_tree_ui, brew_modal]
	for p in panels:
		if p.visible:
			p.hide()
	ui_root.visible = false
	if DisplayServer.get_name() == "headless" or OS.has_feature("headless"):
		await get_tree().process_frame
		await get_tree().process_frame
	else:
		await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null or img.get_width() <= 0:
		img = Image.create(1280, 720, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.14, 0.11, 0.09))
	ui_root.visible = true

	var caption := Locale.t("SNAPSHOT_CAPTION")
	if OS.has_feature("web"):
		var b64 := Marshalls.raw_to_base64(img.save_png_to_buffer())
		var js := """
			var a = document.createElement('a');
			a.href = 'data:image/png;base64,%s';
			a.download = '%s';
			document.body.appendChild(a); a.click(); a.remove();
		""" % [b64, ThemeManager.get_snapshot_filename()]
		JavaScriptBridge.eval(js, true)
		JavaScriptBridge.eval("navigator.clipboard && navigator.clipboard.writeText(%s);" % JSON.stringify(caption), true)
	else:
		img.save_png("user://%s" % ThemeManager.get_snapshot_filename())
		DisplayServer.clipboard_set(caption)

	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 240)
	$YSortRoot.add_child(floater)
	floater.show_text(Locale.t("SNAPSHOT_SAVED"), Color(1, 0.85, 0.95))


func _on_invite() -> void:
	# 초대 링크 복사 + 최초 1회 보상(한정 네온 + 코인)
	var link := "https://lofiharu.itch.io/serenity-ryokan-garden?ref=invite" if ThemeManager.get_active_id() == ThemeManager.THEME_JAPANESE_RYOKAN else "https://lofiharu.itch.io/cozy-neon-rain-cafe?ref=invite"
	if OS.has_feature("web"):
		JavaScriptBridge.eval("navigator.clipboard && navigator.clipboard.writeText(%s);" % JSON.stringify(link), true)
	else:
		DisplayServer.clipboard_set(link)
	var msg := Locale.t("INVITE_COPIED")
	if SaveManager.claim_invite_reward():
		msg = Locale.t("INVITE_REWARD")
		_achievement_mgr().evaluate()
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 300)
	$YSortRoot.add_child(floater)
	floater.show_text(msg, Color(1, 0.8, 0.95))


const AD_REWARD_COINS := 25   # 광고 풀 소진 시 코인 폴백

func _on_reward_ad() -> void:
	# 풀에서 미소유 아이템 1개 지급. 다 모았으면 decor_id="" → 코인 보상.
	var decor_id := SaveManager.next_reward_decor()
	AdManager.show_rewarded_ad(decor_id, func(ok): _on_reward_ad_done(ok, decor_id))


func _on_reward_ad_done(ok: bool, decor_id: String) -> void:
	if not ok:
		return
	var msg := ""
	if decor_id == "":
		SaveManager.add_coins(AD_REWARD_COINS, "ad")   # 풀 소진 → 코인 보상
		msg = Locale.t("AD_REWARD_COINS") % AD_REWARD_COINS
	else:
		msg = "🎁 %s %s" % [Locale.decor_name(decor_id), Locale.t("REDEEM_OK")]
		collection_ui.open_panel()
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 300)
	$YSortRoot.add_child(floater)
	floater.show_text(msg, Color(0.7, 1.0, 0.85))


func _on_day_cycle_timeout() -> void:
	hour = (hour + 1) % 24
	_apply_time_of_day()


func _apply_time_of_day() -> void:
	time_label.text = "%02d:00" % hour
	if hour >= 6 and hour < 18:
		canvas_modulate.color = Color(0.92, 0.95, 1.0, 1.0)
	else:
		canvas_modulate.color = Color(0.78, 0.72, 0.95, 1.0)
	if cafe_bg and cafe_bg.has_method("set_time_of_day"):
		cafe_bg.set_time_of_day(hour)


func _update_hud() -> void:
	coin_label.text = "💰 %d" % SaveManager.get_coins()
	level_label.text = "Lv.%d" % SaveManager.get_cafe_level()


func _on_level_up(new_level: int) -> void:
	level_label.text = "Lv.%d" % new_level
	var floater := preload("res://scenes/FloatingText.tscn").instantiate()
	floater.position = Vector2(640, 200)
	$YSortRoot.add_child(floater)
	floater.show_text(Locale.t("LEVEL_UP") % new_level, Color(0.8, 0.9, 1))
	_achievement_mgr().evaluate()


func _achievement_mgr() -> Node:
	return get_node("/root/AchievementManager")
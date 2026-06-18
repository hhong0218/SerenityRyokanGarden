extends Control

@export var lemon_squeezy_url := "https://lofiharu.lemonsqueezy.com"
@export var stripe_url := "https://buy.stripe.com/placeholder"
@export var kofi_url := "https://ko-fi.com/lofiharu"
@export var itch_premium_url := "https://lofiharu.itch.io/cozy-neon-rain-cafe"

@onready var title_label: Label = $Panel/VBox/Title
@onready var lemon_btn: Button = $Panel/VBox/LemonSqueezyBtn
@onready var stripe_btn: Button = $Panel/VBox/StripeBtn
@onready var kofi_btn: Button = $Panel/VBox/KofiBtn
@onready var premium_panel: PanelContainer = $PremiumPanel
@onready var premium_title: Label = $PremiumPanel/Margin/VBox/PremiumTitle
@onready var premium_list: VBoxContainer = $PremiumPanel/Margin/VBox/PackList
@onready var premium_close: Button = $PremiumPanel/Margin/VBox/ClosePremiumBtn

var _redeem_input: LineEdit
var _redeem_btn: Button
var _redeem_result: Label


func _ready() -> void:
	add_to_group("support_panel")
	lemon_btn.pressed.connect(func(): _open_url(lemon_squeezy_url))
	stripe_btn.pressed.connect(func(): _open_url(stripe_url))
	kofi_btn.pressed.connect(func(): _open_url(kofi_url))
	premium_close.pressed.connect(func(): premium_panel.hide())
	_build_redeem_ui()
	# 좌측 메뉴 칼럼 안에 있어 화면 밖으로 잘리던 문제 → 최상위로 띄워 화면 중앙 배치
	premium_panel.top_level = true
	premium_panel.z_index = 200
	premium_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	premium_panel.hide()
	# 수익화 1순위 = Ko-fi. Stripe/Lemon 은 실제 상품 연동 전까지 숨김(분위기 보호).
	lemon_btn.hide()
	stripe_btn.hide()
	_apply_locale()
	Locale.locale_changed.connect(_apply_locale)


func _apply_locale() -> void:
	title_label.text = Locale.t("SUPPORT_TITLE")
	kofi_btn.text = Locale.t("BTN_KOFI")
	premium_title.text = Locale.t("BTN_PREMIUM_PACK")
	premium_close.text = Locale.t("BTN_CLOSE")
	if _redeem_btn:
		_redeem_btn.text = Locale.t("BTN_REDEEM")
	_build_premium_packs()


func open_premium() -> void:
	premium_panel.show()
	premium_panel.reset_size()
	_center_premium.call_deferred()


func _center_premium() -> void:
	# 콘텐츠 크기 계산 후 화면 정중앙으로
	premium_panel.reset_size()
	var vp := get_viewport_rect().size
	var ps := premium_panel.size
	premium_panel.position = ((vp - ps) * 0.5).round()


func _build_premium_packs() -> void:
	for child in premium_list.get_children():
		child.queue_free()
	# 티어 차별화 — 테마별 팩 순서
	var order: Array[String] = []
	if ThemeManager and ThemeManager.get_active_id() == ThemeManager.THEME_JAPANESE_RYOKAN:
		order = ["sakura_spring", "momiji_autumn", "onsen_twilight", "tea_ceremony", "snow_garden"]
	else:
		order = ["midnight", "cyberpunk", "pets"]
	var emoji := {"STANDARD": "🔵", "PREMIUM": "🟣", "DELUXE": "❄️" if order.has("snow_garden") else "🐾"}
	for pack_id in order:
		if not DecorCatalog.PREMIUM_PACKS.has(pack_id):
			continue
		var pack: Dictionary = DecorCatalog.get_premium_pack(pack_id)
		var tier: String = pack.get("tier", "")
		var btn := Button.new()
		btn.clip_text = false
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(360, 0)
		btn.add_theme_font_size_override("font_size", 15)
		# 1행: 티어·팩명·가격 / 2행: 설명(개수 포함) — 전부 현재 언어로
		btn.text = "%s %s   %s · %s\n%s" % [
			emoji.get(tier, ""), Locale.t("TIER_" + tier), Locale.t("PACK_" + pack_id),
			pack.get("price_label", ""), Locale.t("PACKDESC_" + pack_id),
		]
		# 팩 버튼 → Ko-fi(코드 구매처). 결제 후 받은 코드를 아래 입력창에 넣어 해금.
		btn.pressed.connect(_open_url.bind(kofi_url))
		premium_list.add_child(btn)


func _build_redeem_ui() -> void:
	var vbox := $PremiumPanel/Margin/VBox
	var sep := HSeparator.new()
	vbox.add_child(sep)
	var hint := Label.new()
	hint.text = Locale.t("REDEEM_HINT")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 12)
	hint.modulate = Color(0.8, 0.75, 0.95)
	vbox.add_child(hint)
	_redeem_input = LineEdit.new()
	_redeem_input.placeholder_text = "LOFI-XXXX-XXXX-XX"
	_redeem_input.custom_minimum_size = Vector2(360, 0)
	_redeem_input.text_submitted.connect(func(_t): _on_redeem())
	vbox.add_child(_redeem_input)
	_redeem_btn = Button.new()
	_redeem_btn.pressed.connect(_on_redeem)
	vbox.add_child(_redeem_btn)
	_redeem_result = Label.new()
	_redeem_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_redeem_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_redeem_result)
	# 닫기 버튼을 항상 맨 아래로
	vbox.move_child(premium_close, vbox.get_child_count() - 1)


func _on_redeem() -> void:
	if _redeem_input == null:
		return
	var res := SaveManager.redeem_pack_code(_redeem_input.text)
	if res.get("ok", false):
		var pack_name: String = Locale.t("PACK_" + str(res.get("pack", "")))
		_redeem_result.text = "✅ %s · %d %s %s" % [pack_name, int(res.get("count", 0)), Locale.t("REDEEM_ITEMS"), Locale.t("REDEEM_OK")]
		_redeem_result.modulate = Color(0.5, 1.0, 0.6)
		_redeem_input.text = ""
		# 데코 UI가 열려 있으면 즉시 갱신
		var du := get_tree().get_first_node_in_group("decor_ui")
		if du and du.has_method("_refresh_grid"):
			du._refresh_grid()
	else:
		_redeem_result.text = "❌ " + Locale.t(str(res.get("msg", "REDEEM_INVALID")))
		_redeem_result.modulate = Color(1.0, 0.5, 0.5)


func _open_url(url: String) -> void:
	if url.is_empty():
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.open('%s', '_blank');" % url, true)
	else:
		OS.shell_open(url)
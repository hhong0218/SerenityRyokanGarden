extends Control

@onready var title_label: Label = $Panel/Margin/VBox/Title
@onready var percent_label: Label = $Panel/Margin/VBox/PercentLabel
@onready var list_box: VBoxContainer = $Panel/Margin/VBox/Scroll/AchievementList
@onready var close_btn: Button = $Panel/Margin/VBox/CloseBtn


func _ready() -> void:
	hide()
	close_btn.pressed.connect(func(): hide())
	SaveManager.decor_changed.connect(_refresh)
	_apply_locale()
	Locale.locale_changed.connect(_apply_locale)


func _apply_locale() -> void:
	title_label.text = Locale.t("COLLECTION_TITLE")
	close_btn.text = Locale.t("BTN_CLOSE")
	if visible:
		_refresh()


func open_panel() -> void:
	show()
	_refresh()


func _refresh() -> void:
	var defs: Array = get_node("/root/AchievementManager").get_definitions()
	var ach_done := 0
	for def in defs:
		if SaveManager.has_achievement(def["id"]):
			ach_done += 1
	var drinks: int = int(SaveManager.data.get("unlocked_menu", []).size())
	percent_label.text = Locale.t("COLLECTION_STATS") % [
		SaveManager.get_collection_percent(),
		drinks,
		ach_done, defs.size(),
		SaveManager.get_cafe_level(),
		SaveManager.get_coins(),
	]
	list_box.add_theme_constant_override("separation", 7)
	for child in list_box.get_children():
		child.queue_free()
	# 완료 먼저, 미완료 나중 — 한눈에 보이게
	var done_list: Array = []
	var lock_list: Array = []
	for def in defs:
		if SaveManager.has_achievement(def["id"]):
			done_list.append(def)
		else:
			lock_list.append(def)
	for def in done_list + lock_list:
		var lbl := Label.new()
		var done := SaveManager.has_achievement(def["id"])
		var mark := "✅" if done else "🔒"
		lbl.text = "%s  %s   +%d💰" % [mark, Locale.t("ACH_" + str(def["id"])), def["reward"]]
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.modulate = Color(0.7, 1.0, 0.8) if done else Color(0.62, 0.6, 0.72)
		list_box.add_child(lbl)
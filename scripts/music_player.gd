extends Control

const BG_PLAYER_SCENE := preload(
	"res://addons/maaacks_music_controller/base/scenes/music_players/background_music_player.tscn"
)
const VISUALIZER_BARS := 16

var track_list: Array[String] = []

@onready var lp_disc: Control = $LP_Disc
@onready var track_label: Label = $TrackLabel
@onready var progress: ProgressBar = $ProgressBar
@onready var visualizer: HBoxContainer = $Visualizer
@onready var header: Label = $Header
@onready var yt_links_btn: Button = $MusicLinkBtn

var current_idx := 0
var _album_idx := 0
var _shuffle := false
var _disc_tween: Tween = null
var _bg_player: AudioStreamPlayer = null
var _viz_bars: Array[ColorRect] = []
var _viz_phase := 0.0
var _album_prev_btn: Button = null
var _album_next_btn: Button = null
var _spectrum: AudioEffectSpectrumAnalyzerInstance = null
var _yt_popup: PopupPanel = null


func _ready() -> void:
	$PlayButton.pressed.connect(_on_play)
	$NextButton.pressed.connect(_on_next)
	$ShuffleButton.pressed.connect(_on_shuffle_pressed)

	_bg_player = BG_PLAYER_SCENE.instantiate()
	_bg_player.name = "BackgroundMusicPlayer"
	_bg_player.autoplay = false
	add_child(_bg_player)
	_bg_player.finished.connect(_on_track_finished)
	_setup_spectrum()
	_setup_yt_links_ui()

	for child in visualizer.get_children():
		if child is ColorRect:
			child.size_flags_vertical = Control.SIZE_SHRINK_END
			_viz_bars.append(child)

	_album_idx = clampi(int(SaveManager.data.get("album_index", 0)), 0, max(0, _get_albums().size() - 1))
	current_idx = int(SaveManager.data.get("playlist_index", 0))
	_setup_album_controls()
	_rebuild_playlist()
	play_current()

	ThemeManager.theme_changed.connect(_on_theme_changed)
	Locale.locale_changed.connect(_refresh_locale)
	_refresh_locale()


func _get_albums() -> Array:
	return ThemeManager.get_albums()


func _setup_yt_links_ui() -> void:
	_yt_popup = PopupPanel.new()
	_yt_popup.name = "YTLinksPopup"
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)
	_yt_popup.add_child(margin)

	for key in ["YT_CHANNEL", "YT_8H_MIX", "YT_LIVE", "YT_SUBSCRIBE"]:
		var btn := Button.new()
		btn.name = key
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(_open_yt_link.bind(key))
		vbox.add_child(btn)

	yt_links_btn.pressed.connect(_toggle_yt_popup)
	add_child(_yt_popup)


func _refresh_locale() -> void:
	yt_links_btn.text = Locale.t("YT_MENU_BTN")
	if _yt_popup:
		for key in ["YT_CHANNEL", "YT_8H_MIX", "YT_LIVE", "YT_SUBSCRIBE"]:
			var b := _yt_popup.find_child(key, true, false) as Button
			if b:
				b.text = Locale.t(key)


func _toggle_yt_popup() -> void:
	if _yt_popup.visible:
		_yt_popup.hide()
	else:
		var gp := yt_links_btn.global_position
		_yt_popup.position = Vector2i(int(gp.x), int(gp.y - 148))
		_yt_popup.popup()


func _open_yt_link(key: String) -> void:
	SaveManager.record_yt_click()
	var ach := get_node_or_null("/root/AchievementManager")
	if ach and ach.has_method("evaluate"):
		ach.evaluate()

	var url := ""
	match key:
		"YT_CHANNEL":
			url = ThemeManager.get_channel_url()
		"YT_8H_MIX":
			url = ThemeManager.get_8h_mix_url()
		"YT_LIVE":
			url = ThemeManager.get_live_url()
		"YT_SUBSCRIBE":
			url = ThemeManager.get_subscribe_url()

	_yt_popup.hide()
	_open_url(url)


func _open_url(url: String) -> void:
	if url == "":
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.open('%s', '_blank');" % url, true)
	else:
		OS.shell_open(url)


func _on_theme_changed(_tid: String) -> void:
	_album_idx = 0
	current_idx = 0
	_update_album_ui()
	_rebuild_playlist()
	play_current()
	_refresh_locale()


func _setup_album_controls() -> void:
	_album_prev_btn = Button.new()
	_album_prev_btn.text = "◀"
	_album_prev_btn.flat = true
	_album_prev_btn.position = Vector2(10, 8)
	_album_prev_btn.size = Vector2(26, 26)
	_album_prev_btn.pressed.connect(_cycle_album.bind(-1))
	add_child(_album_prev_btn)

	_album_next_btn = Button.new()
	_album_next_btn.text = "▶"
	_album_next_btn.flat = true
	_album_next_btn.position = Vector2(404, 8)
	_album_next_btn.size = Vector2(26, 26)
	_album_next_btn.pressed.connect(_cycle_album.bind(1))
	add_child(_album_next_btn)

	_update_album_ui()


func _update_album_ui() -> void:
	var albums := _get_albums()
	var multi := albums.size() > 1
	if _album_prev_btn:
		_album_prev_btn.visible = multi
	if _album_next_btn:
		_album_next_btn.visible = multi
	if header and albums.size() > _album_idx:
		header.text = "♫ %s" % str(albums[_album_idx].get("name", "Serenity"))


func _cycle_album(dir: int) -> void:
	var albums := _get_albums()
	if albums.size() <= 1:
		return
	_album_idx = (_album_idx + dir + albums.size()) % albums.size()
	SaveManager.data["album_index"] = _album_idx
	SaveManager.save_game()
	_update_album_ui()
	_rebuild_playlist()
	current_idx = 0
	play_current()


func _rebuild_playlist() -> void:
	var avail: Array[String] = []
	var albums := _get_albums()
	if albums.is_empty():
		track_list = []
		return
	var album: Dictionary = albums[_album_idx]
	for tid in album.get("tracks", []):
		var p := ThemeManager.get_track_path(str(tid))
		if p != "" and ResourceLoader.exists(p):
			avail.append(p)
	track_list = avail
	current_idx = clampi(current_idx, 0, max(0, track_list.size() - 1))


func _setup_spectrum() -> void:
	var bus_idx := AudioServer.get_bus_index(_bg_player.bus)
	if bus_idx < 0:
		bus_idx = 0
	for i in AudioServer.get_bus_effect_count(bus_idx):
		if AudioServer.get_bus_effect(bus_idx, i) is AudioEffectSpectrumAnalyzer:
			_spectrum = AudioServer.get_bus_effect_instance(bus_idx, i)
			return
	var analyzer := AudioEffectSpectrumAnalyzer.new()
	analyzer.buffer_length = 0.1
	AudioServer.add_bus_effect(bus_idx, analyzer)
	var eff_idx := AudioServer.get_bus_effect_count(bus_idx) - 1
	_spectrum = AudioServer.get_bus_effect_instance(bus_idx, eff_idx)


func _get_active_player() -> AudioStreamPlayer:
	return _bg_player


func play_current() -> void:
	if track_list.is_empty():
		track_label.text = Locale.t("MUSIC_NO_TRACK")
		return

	current_idx = clampi(current_idx, 0, track_list.size() - 1)
	var path: String = track_list[current_idx]

	if ResourceLoader.exists(path):
		var stream := load(path)
		if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
			stream.loop = false
		_bg_player.stream = stream
		_bg_player.play()
		track_label.text = Locale.t("MUSIC_TRACK") % _display_track_num()
	else:
		track_label.text = Locale.t("MUSIC_COMING_SOON") % _display_track_num()

	SaveManager.set_playlist_index(current_idx)
	_start_disc_spin()


func _display_track_num() -> int:
	return (_album_idx * 12) + current_idx + 1


func _on_track_finished() -> void:
	if _shuffle:
		_shuffle_next()
	else:
		next_track()


func next_track() -> void:
	if track_list.is_empty():
		return
	current_idx = (current_idx + 1) % track_list.size()
	play_current()


func _on_next() -> void:
	if _shuffle:
		_shuffle_next()
	else:
		next_track()


func _shuffle_next() -> void:
	if track_list.size() <= 1:
		play_current()
		return
	var n := current_idx
	while n == current_idx:
		n = randi() % track_list.size()
	current_idx = n
	play_current()


func _on_shuffle_pressed() -> void:
	_shuffle = not _shuffle
	var sakura := ThemeManager.get_active_id() == ThemeManager.THEME_JAPANESE_RYOKAN
	$ShuffleButton.modulate = Color(1.0, 0.82, 0.88) if (_shuffle and sakura) else (
		Color(0.5, 1.0, 0.7) if _shuffle else Color(1, 1, 1))
	if _shuffle:
		_shuffle_next()


func _on_play() -> void:
	var player := _get_active_player()
	if player.stream == null:
		play_current()
		return

	if player.playing and not player.stream_paused:
		player.stream_paused = true
		_stop_disc_spin()
	else:
		if player.stream_paused:
			player.stream_paused = false
		else:
			player.play()
		_start_disc_spin()


func _process(delta: float) -> void:
	var player := _get_active_player()
	var is_playing := player.playing and player.stream and not player.stream_paused

	if is_playing:
		var length := player.stream.get_length()
		if length > 0.0:
			progress.value = player.get_playback_position() / length
	else:
		progress.value = 0.0

	_update_visualizer(delta, is_playing)


func _update_visualizer(delta: float, is_playing: bool) -> void:
	var n := _viz_bars.size()
	var hue_base := ThemeManager.get_visualizer_hue_base()
	if not is_playing:
		_viz_phase += delta * 1.2
		for i in n:
			var bar: ColorRect = _viz_bars[i]
			var wave := sin(_viz_phase + i * 0.55) * 0.5 + 0.5
			bar.custom_minimum_size.y = lerpf(4.0, 13.0, wave)
			bar.color = Color.from_hsv(hue_base + float(i) * 0.012, 0.45, 1.0, 0.35)
		return

	var bus_idx := AudioServer.get_bus_index(_bg_player.bus)
	if bus_idx < 0:
		bus_idx = 0
	var peak_db := maxf(AudioServer.get_bus_peak_volume_left_db(bus_idx, 0),
			AudioServer.get_bus_peak_volume_right_db(bus_idx, 0))
	var level := clampf((peak_db + 48.0) / 48.0, 0.0, 1.0)
	_viz_phase += delta * 9.0
	var k := clampf(delta * 18.0, 0.0, 1.0)
	var min_f := 60.0
	var max_f := 16000.0
	for i in n:
		var band := 1.0
		if _spectrum != null:
			var f_lo := min_f * pow(max_f / min_f, float(i) / float(n))
			var f_hi := min_f * pow(max_f / min_f, float(i + 1) / float(n))
			var mag := _spectrum.get_magnitude_for_frequency_range(f_lo, f_hi).length()
			band = clampf((linear_to_db(maxf(mag, 0.0000001)) + 60.0) / 60.0, 0.0, 1.0)
		var base := 0.22 + 0.20 * (sin(_viz_phase + i * 0.5) * 0.5 + 0.5)
		var energy := clampf(base + level * (0.55 + 0.45 * band), 0.0, 1.0)
		var target := lerpf(6.0, 54.0, energy)
		var bar: ColorRect = _viz_bars[i]
		var h := lerpf(bar.custom_minimum_size.y, target, k)
		bar.custom_minimum_size.y = h
		bar.size.y = h
		bar.color = Color.from_hsv(hue_base + float(i) * 0.012, 0.50, 1.0, 0.85)


func _start_disc_spin() -> void:
	_stop_disc_spin()
	lp_disc.rotation_degrees = 0.0
	_disc_tween = create_tween()
	_disc_tween.set_loops()
	_disc_tween.tween_property(lp_disc, "rotation_degrees", 360.0, 5.5)


func _stop_disc_spin() -> void:
	if _disc_tween:
		_disc_tween.kill()
		_disc_tween = null
extends SceneTree
## 8시간 YouTube 믹스 export — PureFlow.Aesthetic / NeonRainRefuge
## 실행: godot --headless --path . -s res://tools/youtube_export.gd
##       godot --headless --path . -s res://tools/youtube_export.gd -- --theme=ryokan

const DEFAULT_DURATION := 28800  # 8h

func _initialize() -> void:
	var theme: String = "ryokan"
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--theme="):
			theme = arg.substr(8)
	_run_export(theme)
	quit(0)


func _run_export(theme: String) -> void:
	var audio_dir: String = str(ProjectSettings.get_setting(
		"serenity/youtube/ryokan_audio_dir" if theme == "ryokan" else "serenity/youtube/cyberpunk_audio_dir",
		"res://themes/japanese_ryokan/audio/"
	))
	var duration: int = int(ProjectSettings.get_setting("serenity/youtube/export_duration_sec", DEFAULT_DURATION))
	var bitrate: String = str(ProjectSettings.get_setting("serenity/youtube/export_bitrate", "192k"))
	var nature_rel: String = str(ProjectSettings.get_setting("serenity/youtube/nature_layer", ""))

	var audio_abs: String = ProjectSettings.globalize_path(audio_dir)
	var out_abs: String = OS.get_user_data_dir().path_join("youtube_export")
	DirAccess.make_dir_recursive_absolute(out_abs)

	var prefix: String = "healing_track_" if theme == "ryokan" else "lofi_track_"
	var tracks: PackedStringArray = _collect_tracks(audio_abs, prefix)
	if tracks.is_empty():
		push_error("No tracks in %s (prefix %s)" % [audio_abs, prefix])
		return

	print("[youtube_export] theme=%s tracks=%d duration=%ds" % [theme, tracks.size(), duration])

	var cycle_mp3: String = out_abs.path_join("cycle_%s.mp3" % theme)
	_concat_tracks(tracks, cycle_mp3, bitrate)

	var music_8h: String = out_abs.path_join("music_8h_%s.mp3" % theme)
	_loop_to_duration(cycle_mp3, music_8h, duration, 0.75, bitrate)

	var final_name: String = "PureFlowAesthetic_8h_mix.mp3" if theme == "ryokan" else "NeonRainRefuge_8h_mix.mp3"
	var final_mp3: String = out_abs.path_join(final_name)

	if nature_rel != "":
		var nature_abs := ProjectSettings.globalize_path(nature_rel)
		if FileAccess.file_exists(nature_abs):
			var nature_8h: String = out_abs.path_join("nature_8h.mp3")
			_loop_to_duration(nature_abs, nature_8h, duration, 0.30, bitrate)
			_mix_two(music_8h, nature_8h, final_mp3, duration, bitrate)
		else:
			DirAccess.copy_absolute(music_8h, final_mp3)
	else:
		DirAccess.copy_absolute(music_8h, final_mp3)

	print("[youtube_export] DONE: %s" % final_mp3)
	print("[youtube_export] Upload to @PureFlowAesthetic then set project.godot serenity/youtube/ryokan_8h_video_id")


func _collect_tracks(dir: String, prefix: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for i in range(1, 25):
		var name := "%s%02d.ogg" % [prefix, i]
		var path := dir.path_join(name)
		if FileAccess.file_exists(path):
			result.append(path)
	return result


func _concat_tracks(paths: PackedStringArray, output: String, bitrate: String) -> void:
	var list_file: String = output.get_base_dir().path_join("concat_list.txt")
	var f: FileAccess = FileAccess.open(list_file, FileAccess.WRITE)
	for p in paths:
		f.store_line("file '%s'" % p.replace("'", "'\\''"))
	f.close()
	_exec(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", list_file,
		"-c:a", "libmp3lame", "-b:a", bitrate, output], "concat")


func _loop_to_duration(src: String, dst: String, duration: int, volume: float, bitrate: String) -> void:
	var fade_out: int = duration - 10
	_exec(["ffmpeg", "-y", "-stream_loop", "-1", "-i", src, "-t", str(duration),
		"-af", "volume=%f,afade=t=in:st=0:d=5,afade=t=out:st=%d:d=10" % [volume, fade_out],
		"-c:a", "aac", "-b:a", bitrate, dst], "loop")


func _mix_two(music: String, nature: String, output: String, duration: int, bitrate: String) -> void:
	_exec(["ffmpeg", "-y", "-i", music, "-i", nature,
		"-filter_complex", "[0:a][1:a]amix=inputs=2:duration=longest:normalize=0",
		"-t", str(duration), "-c:a", "aac", "-b:a", bitrate, output], "mix")


func _exec(cmd: PackedStringArray, label: String) -> void:
	var output: Array = []
	var code: int = OS.execute(cmd[0], cmd.slice(1), output, true, false)
	if code != 0:
		push_error("ffmpeg %s failed (%d): %s" % [label, code, str(output)])
	else:
		print("ffmpeg %s OK" % label)
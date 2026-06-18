extends Node2D

@onready var neon_glows: Array[CanvasItem] = [
	$WindowArea/NeonSignPink,
	$WindowArea/NeonSignCyan,
	$WindowArea/WindowGlowOuter,
	$CafeInterior/CafeCounter/CounterNeonTrim,
	$CafeInterior/NeonSignText,
]
@onready var floating_nodes: Array[Node2D] = [
	$CafeInterior/FloatingLamp,
	$CafeInterior/FloatingPlant,
	$CafeInterior/CatPlaceholder,
	$CafeInterior/SteamCup,
]


func _ready() -> void:
	_start_glow_pulse()
	_start_floating()


func _start_glow_pulse() -> void:
	for glow in neon_glows:
		if glow == null:
			continue
		var base_a := glow.modulate.a
		var tween := create_tween().set_loops()
		tween.tween_property(glow, "modulate:a", base_a * 0.45, 1.4).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(glow, "modulate:a", base_a, 1.4).set_ease(Tween.EASE_IN_OUT)


func _start_floating() -> void:
	for node in floating_nodes:
		if node == null:
			continue
		var base_y := node.position.y
		var offset := 5.0 + randf() * 4.0
		var duration := 2.2 + randf() * 1.2
		var tween := create_tween().set_loops()
		tween.tween_property(node, "position:y", base_y - offset, duration).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(node, "position:y", base_y + offset, duration).set_ease(Tween.EASE_IN_OUT)
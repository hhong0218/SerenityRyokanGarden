extends Node2D

@onready var label: Label = $Label


func show_text(text: String, color: Color = Color(1, 0.85, 0.4)) -> void:
	if label == null:  # 트리 추가 전 호출돼도 안전하게
		label = get_node("Label")
	label.text = text
	label.modulate = color
	modulate.a = 1.0
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - 48.0, 1.2)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 1.2)
	tween.tween_callback(queue_free)

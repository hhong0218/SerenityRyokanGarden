extends SceneTree
## 비주얼라이저 바가 HBoxContainer 안에서 높이가 실제로 변하는지 검증(헤드리스).
## 회귀 방지: ColorRect 의 size_flags_vertical 이 기본값 FILL 이면 컨테이너가
## 모든 바를 컨테이너 높이(64px)로 강제 → 코드의 높이 애니메이션이 전부 무시되어
## 비주얼라이저가 "전혀 안 움직임". SHRINK_END 여야 custom_minimum_size.y 대로 변한다.
## 실행: godot --headless --path . -s res://tools/test_visualizer_layout.gd

var _frame := 0
var _mp: Control = null
var _viz: Container = null


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		var packed: PackedScene = load("res://scenes/MusicPlayer.tscn")
		if packed == null:
			printerr("TEST_FAIL: MusicPlayer.tscn 로드 실패")
			quit(1)
			return true
		_mp = packed.instantiate()
		root.add_child(_mp)
		return false
	if _frame == 4:
		# 노드 자체 _process 가 매 프레임 바 높이를 덮어쓰므로 멈추고 직접 제어
		_mp.set_process(false)
		_viz = _mp.get_node("Visualizer")
		var bars: Array = _collect_bars()
		if bars.size() < 2:
			printerr("TEST_FAIL: 바 %d개 (기대 16)" % bars.size())
			quit(1)
			return true
		bars[0].custom_minimum_size.y = 50.0
		bars[1].custom_minimum_size.y = 10.0
		return false
	if _frame >= 8:
		var bars: Array = _collect_bars()
		var h0: float = bars[0].size.y
		var h1: float = bars[1].size.y
		var cont_h: float = _viz.size.y
		var fails: Array = []
		# 핵심: 바 높이는 설정한 min(50,10)을 따라야 한다.
		# FILL(버그)이면 컨테이너가 둘 다 ≈cont_h(64)로 강제 → 애니메이션 불가.
		if absf(h0 - 50.0) > 2.0:
			fails.append("Bar0 높이=%.1f (기대 ~50, FILL이면 ~%.1f)" % [h0, cont_h])
		if absf(h1 - 10.0) > 2.0:
			fails.append("Bar1 높이=%.1f (기대 ~10, FILL이면 ~%.1f)" % [h1, cont_h])
		if fails.is_empty():
			print("TEST_OK: 비주얼라이저 바 높이 자유 변화 (Bar0=%.1f Bar1=%.1f 컨테이너=%.1f)"
					% [h0, h1, cont_h])
			quit(0)
		else:
			printerr("TEST_FAIL: 비주얼라이저 바가 컨테이너 높이에 고정됨 — 레이아웃 버그")
			for f in fails:
				printerr("  - " + str(f))
			quit(1)
	return false


func _collect_bars() -> Array:
	var bars: Array = []
	for c in _viz.get_children():
		if c is ColorRect:
			bars.append(c)
	return bars

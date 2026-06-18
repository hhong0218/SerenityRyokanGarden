extends SceneTree

# gen_codes.py 와 동일 알고리즘인지 대조 (autoload 불필요 — 인라인 복제)
const ALPHABET := "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
const SECRET := "DADON_NEONRAIN_2026"


func fnv1a(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h = (h ^ s.unicode_at(i)) & 0xFFFFFFFF
		h = (h * 16777619) & 0xFFFFFFFF
	return h


func cks(p: String, b: String) -> String:
	var h := fnv1a(SECRET + "|" + p + "|" + b)
	return ALPHABET[h % 32] + ALPHABET[(h / 32) % 32]


func _init() -> void:
	for pair in [["PETS", "ABCD"], ["CYBR", "2345"], ["MIDN", "ZZZZ"], ["PETS", "M7Q4"]]:
		print(pair[0], " ", pair[1], " ", cks(pair[0], pair[1]))
	quit()

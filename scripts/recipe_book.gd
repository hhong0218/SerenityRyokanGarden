extends Node
## 음료 레시피 + 재료(베이스/밀크/시럽/토핑).
## 무실패 철학: 틀려도 서빙됨. 레시피와 일치하면 "퍼펙트" 보너스.

const CATEGORIES: Array[String] = ["base", "milk", "syrup", "topping"]

const CATEGORY_LABELS := {
	"base": "베이스", "milk": "밀크", "syrup": "시럽", "topping": "토핑",
}

# id -> {name, category, level_req}
const INGREDIENTS := {
	# base
	"espresso": {"name": "에스프레소", "category": "base", "level_req": 1},
	"herbtea": {"name": "허브", "category": "base", "level_req": 1},
	"cocoa_b": {"name": "코코아", "category": "base", "level_req": 2},
	"matcha_b": {"name": "말차", "category": "base", "level_req": 2},
	"coldbrew_b": {"name": "콜드브루", "category": "base", "level_req": 3},
	"cake_b": {"name": "케이크 시트", "category": "base", "level_req": 4},
	# milk
	"no_milk": {"name": "없음", "category": "milk", "level_req": 1},
	"milk": {"name": "우유", "category": "milk", "level_req": 1},
	"oatmilk": {"name": "오트밀크", "category": "milk", "level_req": 4},
	# syrup
	"no_syrup": {"name": "없음", "category": "syrup", "level_req": 1},
	"caramel": {"name": "카라멜", "category": "syrup", "level_req": 2},
	"vanilla": {"name": "바닐라", "category": "syrup", "level_req": 3},
	"neon_syrup": {"name": "네온 시럽", "category": "syrup", "level_req": 6},
	# topping
	"no_topping": {"name": "없음", "category": "topping", "level_req": 1},
	"foam": {"name": "폼", "category": "topping", "level_req": 1},
	"whip": {"name": "휘핑", "category": "topping", "level_req": 3},
	"glaze": {"name": "네온 글레이즈", "category": "topping", "level_req": 4},
	"neon_powder": {"name": "네온 파우더", "category": "topping", "level_req": 6},
}

# drink_id -> {base, milk, syrup, topping}
const RECIPES := {
	"americano": {"base": "espresso", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"latte": {"base": "espresso", "milk": "milk", "syrup": "no_syrup", "topping": "foam"},
	"tea": {"base": "herbtea", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"mocha": {"base": "espresso", "milk": "milk", "syrup": "caramel", "topping": "foam"},
	"matcha": {"base": "matcha_b", "milk": "milk", "syrup": "no_syrup", "topping": "foam"},
	"cocoa": {"base": "cocoa_b", "milk": "milk", "syrup": "no_syrup", "topping": "whip"},
	"cake": {"base": "cake_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "glaze"},
	"coldbrew": {"base": "coldbrew_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"special_blend": {"base": "espresso", "milk": "oatmilk", "syrup": "vanilla", "topping": "foam"},
	"galaxy_latte": {"base": "espresso", "milk": "oatmilk", "syrup": "neon_syrup", "topping": "neon_powder"},
	"neon_float": {"base": "coldbrew_b", "milk": "no_milk", "syrup": "neon_syrup", "topping": "neon_powder"},
	"signature": {"base": "coldbrew_b", "milk": "oatmilk", "syrup": "neon_syrup", "topping": "whip"},
	# japanese_ryokan menus
	"usucha": {"base": "matcha_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"matcha_latte": {"base": "matcha_b", "milk": "milk", "syrup": "no_syrup", "topping": "foam"},
	"koicha": {"base": "matcha_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "foam"},
	"hojicha_latte": {"base": "herbtea", "milk": "milk", "syrup": "no_syrup", "topping": "foam"},
	"genmaicha": {"base": "herbtea", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"matcha_affogato": {"base": "matcha_b", "milk": "milk", "syrup": "vanilla", "topping": "whip"},
	"signature_matcha": {"base": "matcha_b", "milk": "oatmilk", "syrup": "vanilla", "topping": "whip"},
	"yuzu_tea": {"base": "herbtea", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"amazake": {"base": "cocoa_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"warabi_mochi": {"base": "cake_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"omotenashi_set": {"base": "matcha_b", "milk": "milk", "syrup": "caramel", "topping": "whip"},
	"sakura_latte": {"base": "matcha_b", "milk": "milk", "syrup": "vanilla", "topping": "foam"},
	"hanami_dango": {"base": "cake_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"sakura_mochi": {"base": "cake_b", "milk": "no_milk", "syrup": "vanilla", "topping": "no_topping"},
	"hojicha_premium": {"base": "herbtea", "milk": "milk", "syrup": "caramel", "topping": "foam"},
	"kuri_manju": {"base": "cake_b", "milk": "no_milk", "syrup": "caramel", "topping": "no_topping"},
	"wagashi_set": {"base": "cake_b", "milk": "no_milk", "syrup": "vanilla", "topping": "glaze"},
	"yuzu_onsen_tea": {"base": "herbtea", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"onsen_manju": {"base": "cake_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"ceremonial_koicha": {"base": "matcha_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"wagashi_nerikiri": {"base": "cake_b", "milk": "no_milk", "syrup": "vanilla", "topping": "glaze"},
	"oshiruko": {"base": "cocoa_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"yudofu": {"base": "cake_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "no_topping"},
	"shirokoicha": {"base": "matcha_b", "milk": "no_milk", "syrup": "no_syrup", "topping": "whip"},
}


func ingredients_in(category: String) -> Array:
	var out: Array = []
	for id in INGREDIENTS:
		if INGREDIENTS[id]["category"] == category:
			out.append(id)
	return out


func is_unlocked(ing_id: String) -> bool:
	if not INGREDIENTS.has(ing_id):
		return false
	if SaveManager.is_ingredient_unlocked(ing_id):
		return true
	return SaveManager.get_cafe_level() >= int(INGREDIENTS[ing_id]["level_req"])


func ingredient_name(ing_id: String) -> String:
	if INGREDIENTS.has(ing_id):
		return Locale.t("ING_" + ing_id)
	return ing_id


func category_label(cat: String) -> String:
	return Locale.t("CAT_" + cat)


func recipe_for(drink_id: String) -> Dictionary:
	return RECIPES.get(drink_id, {})


## 모든 슬롯이 레시피와 일치하면 perfect
func is_perfect(drink_id: String, selection: Dictionary) -> bool:
	var r := recipe_for(drink_id)
	if r.is_empty():
		return false
	for cat in CATEGORIES:
		if str(selection.get(cat, "")) != str(r.get(cat, "")):
			return false
	return true

extends Node
## Autoload: 테마별 브루잉 테크트리 facade — 정의는 themes/*/data/tech_tree_data.gd

var BRANCHES: Dictionary:
	get: return ThemeManager.get_tech_branches()

var TIER_COST: Dictionary:
	get: return ThemeManager.get_tier_cost()

var TRACK_PATHS: Dictionary:
	get: return ThemeManager.get_track_paths()

var NODES: Dictionary:
	get: return ThemeManager.get_tech_nodes()


func node(node_id: String) -> Dictionary:
	return NODES.get(node_id, {})


func node_cost(node_id: String) -> int:
	var n := node(node_id)
	if n.is_empty():
		return 0
	if n.has("cost"):
		return int(n["cost"])
	return int(TIER_COST.get(int(n.get("tier", 0)), 0))


func node_name(node_id: String) -> String:
	var n := node(node_id)
	if n.is_empty():
		return node_id
	match str(n.get("unlock_type", "")):
		"menu":
			return Locale.drink_name(str(n.get("unlock_id", "")))
		"decor":
			return Locale.decor_name(str(n.get("unlock_id", "")))
		"track":
			var uid: String = str(n.get("unlock_id", ""))
			var num := uid.trim_prefix("track_").lstrip("0")
			var prefix := "Serenity" if ThemeManager.get_active_id() == ThemeManager.THEME_JAPANESE_RYOKAN else "Neon Rain"
			return "%s %s" % [prefix, num if num != "" else uid]
	return str(n.get("name", node_id))


func branch_name(branch: String) -> String:
	return Locale.t("BRANCH_" + branch)


func nodes_in_branch(branch: String) -> Array:
	var out: Array = []
	for id in NODES:
		if NODES[id]["branch"] == branch:
			out.append(id)
	out.sort_custom(func(a, b): return int(NODES[a]["tier"]) < int(NODES[b]["tier"]))
	return out


func branch_ids() -> Array:
	var ids: Array = BRANCHES.keys()
	ids.sort_custom(func(a, b): return int(BRANCHES[a]["order"]) < int(BRANCHES[b]["order"]))
	return ids


func prereqs_met(node_id: String) -> bool:
	var n := node(node_id)
	if n.is_empty():
		return false
	for req in n.get("requires", []):
		if not SaveManager.is_node_unlocked(req):
			return false
	return true


func can_unlock(node_id: String) -> bool:
	if not NODES.has(node_id):
		return false
	if SaveManager.is_node_unlocked(node_id):
		return false
	if not prereqs_met(node_id):
		return false
	return SaveManager.get_coins() >= node_cost(node_id)


func root_nodes() -> Array:
	var out: Array = []
	for id in NODES:
		if node_cost(id) == 0 and node(id).get("requires", []).is_empty():
			out.append(id)
	return out


func free_nodes() -> Array:
	var out: Array = []
	for id in NODES:
		if node_cost(id) == 0:
			out.append(id)
	return out
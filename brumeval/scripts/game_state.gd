extends Node
## État global du jeu (autoload « GameState ») : drapeaux, inventaire, objectif, fin.

signal changed
signal notified(text: String)

const Dialogues = preload("res://scripts/dialogues.gd")

var flags: Dictionary = {}
var inventory: Array[String] = []
var objective: String = ""


func reset() -> void:
	flags.clear()
	inventory.clear()
	objective = ""
	changed.emit()


func has_flag(flag: String) -> bool:
	return bool(flags.get(flag, false))


func set_flag(flag: String, value: bool = true) -> void:
	flags[flag] = value
	changed.emit()


func has_item(id: String) -> bool:
	return inventory.has(id)


func eclat_count() -> int:
	var n := 0
	for id in inventory:
		if id.begins_with("eclat_"):
			n += 1
	return n


## Vrai si toutes les conditions du dictionnaire sont remplies.
## Clés reconnues : if, if_not (drapeaux), has, has_not (objets), eclats (nombre minimal).
func check(cond: Dictionary) -> bool:
	for f in _as_list(cond.get("if", [])):
		if not has_flag(f):
			return false
	for f in _as_list(cond.get("if_not", [])):
		if has_flag(f):
			return false
	for i in _as_list(cond.get("has", [])):
		if not has_item(i):
			return false
	for i in _as_list(cond.get("has_not", [])):
		if has_item(i):
			return false
	if cond.has("eclats") and eclat_count() < int(cond["eclats"]):
		return false
	return true


## Applique les effets du dictionnaire.
## Clés reconnues : set, unset (drapeaux), give, take (objets), objective (texte).
func apply(fx: Dictionary) -> void:
	var touched := false
	for f in _as_list(fx.get("set", [])):
		flags[f] = true
		touched = true
	for f in _as_list(fx.get("unset", [])):
		flags.erase(f)
		touched = true
	for i in _as_list(fx.get("give", [])):
		if not inventory.has(i):
			inventory.append(i)
			notified.emit("Obtenu : " + Dialogues.item_name(i))
			touched = true
	for i in _as_list(fx.get("take", [])):
		if inventory.has(i):
			inventory.erase(i)
			touched = true
	if fx.has("objective"):
		objective = str(fx["objective"])
		notified.emit("Nouvel objectif")
		touched = true
	if touched:
		changed.emit()


func objective_text() -> String:
	return objective.replace("{eclats}", str(eclat_count()))


func _as_list(v: Variant) -> Array:
	if v is Array:
		return v
	if v is String and v != "":
		return [v]
	return []

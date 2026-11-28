extends SceneTree
## Test automatique : joue l'histoire jusqu'à chacune des trois fins.
## godot --headless --script res://tests/playthrough.gd

var main: Node
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _load() -> void:
	var gs = root.get_node("GameState")
	gs.reset()
	if main:
		main.queue_free()
		await _frames(2)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(3)
	main._hud.hide_overlay()
	main._player.frozen = false


func _talk(id: String, picks: Array = []) -> String:
	var it = null
	for e in main._interactables:
		if e.id == id:
			it = e
	main._player.position = it.position + Vector2(0, 30)
	await _frames(2)
	if main._nearest != it:
		_fail("pas à portée de " + id)
		return ""
	main.try_interact()
	var box = main._dialogue
	var ending := ""
	var guard := 0
	var log := []
	while box.is_open() and guard < 40:
		guard += 1
		if box._typing:
			box._finish_typing()
		log.append(box._text.text.left(40))
		var idx := 0
		if not picks.is_empty():
			for i in box._options.size():
				if str(box._options[i]["text"]).contains(picks[0]):
					idx = i
					picks.pop_front()
					break
		if box._pending_end != "":
			ending = box._pending_end
		box._choose(idx)
		await _frames(1)
	print("  ", id, " -> ", log.size(), " répliques")
	return ending


func _fail(msg: String) -> void:
	fails += 1
	push_error("ÉCHEC : " + msg)


func _collect() -> void:
	var gs = root.get_node("GameState")
	await _talk("tobin")
	if gs.has_item("eclat_forge"): _fail("Tobin ne doit rien donner avant Maëlle")
	await _talk("maelle")
	if not gs.has_item("lanterne"): _fail("lanterne")
	await _talk("lise", ["chercher"])
	await _talk("chat", ["Viens"])
	if main._interactables.filter(func(e): return e.id == "chat")[0].visible: _fail("chat encore visible")
	await _talk("lise")
	await _talk("tobin", ["bon"])
	await _talk("gardien", ["ombre", "Réessayer", "brume", "place"])
	await _talk("esprit", ["Qui"])
	if gs.eclat_count() != 3: _fail("éclats = %d" % gs.eclat_count())
	print("  objectif : ", gs.objective_text())


func _run() -> void:
	for choice in [["Restaurer", "restauration"], ["Briser", "liberation"], ["Prendre", "veilleur"]]:
		print("Partie : ", choice[1])
		await _load()
		await _collect()
		var e := await _talk("autel", [choice[0]])
		if e != choice[1]: _fail("fin attendue %s, obtenue %s" % [choice[1], e])
		await _frames(1)
		if main._hud.overlay_mode != "ending": _fail("écran de fin absent")
	print("RÉSULTAT : ", "OK" if fails == 0 else "%d échec(s)" % fails)
	quit(fails)

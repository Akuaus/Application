extends Node2D
## Scène principale : construit la carte, les personnages, la brume et l'interface.

const Dialogues = preload("res://scripts/dialogues.gd")
const MapView = preload("res://scripts/map_view.gd")
const Player = preload("res://scripts/player.gd")
const Interactable = preload("res://scripts/interactable.gd")
const Fog = preload("res://scripts/fog.gd")
const Hud = preload("res://scripts/hud.gd")
const DialogueBox = preload("res://scripts/dialogue_box.gd")

const TILE := 32
const INTERACT_RANGE := 46.0

## Carte ASCII (légende dans map_view.gd). Les lignes trop courtes sont complétées par de la forêt.
const MAP := [
	"############################################################",
	"#.........f.......T...f.....f.................T........f...#",
	"#..RRRR..RRRRRRRR........~~~~~~~~~~~.T.....RRRRRRRRRRRRRR..#",
	"#..R____________R...f..~~~~~~~~~~~~~~~.....R____________R..#",
	"#..R____________R.....~~~~~~~~~~~~~~~~~....R____________R..#",
	"#..R__R_____R___...T..T~~~~~~~~~~~~~~~.....R__R______R__R..#",
	"#..R____________.T.......~~~~~~~~~~~..f.f..R____________R..#",
	"#.T.__R_____R___R...........T.,............R__R______R__R..#",
	"#f.R____________Rf.....Tf.....,.......T....R____________R..#",
	"#..RRRRRR__RRRRRR......T......,..........T.RRRRRR__RRRRRR..#",
	"#........,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,,........#",
	"#.T..........f.....T..........,T.......T...................#",
	"#......ff..........T.....T....,.....T......T...TTf.........#",
	"#~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~#",
	"#~~~~~~~~~~~~~~~~~~~~~~~~~~~~===~~~~~~~~~~~~~~~~~~~~~~~~~~~#",
	"#T.T.TTTT.T..TT.T.T...f.......,........f..........TTT..TT..#",
	"#TTT.T..TTTT.T.TTTT..HHHHH....,..f.HHHHH.............TfTT..#",
	"#TTTTT.TT....TTT..T..HHHHH....,....HHHHH.....TT...TT.TTTT..#",
	"#T..T.T.TT...TTTTTT..HHDHHT...,.T..HHDHH....T...T...T....T.#",
	"#TT.T...TT.TTT.TT.............,..........T....TT...Tf...T.f#",
	"#TTT.T..T.T..TT.T.T.....,,,,,,,,,,,,,,,.T...T..........TTT.#",
	"#...TT.TTfTTT..TT.......,,,,,,,,,,,,,,,...HHHHH.....TTTTT..#",
	"#TTTTTTTT..TTTT.TT......,,,,,,,,,,,,,,,...HHHHH...T.TTTTT..#",
	"#T.T.T.T..T.,,,,,,,,,,,,,,,,,,,,,,,,,,,...HHHHH....T..TT...#",
	"#T.TTTTTTTT.,TT..TT.....,,,,,,,,,,,,,,,...HHDHH.....TT..TTT#",
	"#TTTT.....TT,T..TT......,,,,,,,,,,,,,,,.........T.TT.T.T...#",
	"#..T...TT.TT,T.TT.....f.,,,,,,,,,,,,,,,..TT...f..TT...T..TT#",
	"#....T,,,,,,,T.TTTT...........,...f...............T.T..TT.T#",
	"#.T...,T.TTTT...TTT.HHHHH.....,....HHHHH...T........TTTT.T.#",
	"#.TTTT,T..ff..T..T..HHHHH.....,..T.HHHHH....f......T.T...T.#",
	"#TT.TT,TT.TT.T.TT.T.HHDHH.....,....HHDHHf..........TTTTfT..#",
	"#T....,TTTTT.T.TTfT........f..,f................T......T.T.#",
	"#T....,TT..T.TT...T.......T.........................T...T.f#",
	"#......TT.T......T.T...T.....TTT.TT..T.T.T..T..TT.TT.....T.#",
	"#T...TT...T.TT.T.fT.T.....T.T..T..TTT.T.T.TT.TT...TTTT..T..#",
	"#TT..TTT.T.T.TT.T...TTTTT.T.TT.T.T.T.T.T..TT..TT..TT..TT.T.#",
	"#.TTTT..TT..TTT.TT..TTTTT...TT........TT..TT.TfT....T..T.T.#",
	"############################################################",
]

const PLAYER_START := Vector2i(30, 28)

## Personnages et objets. tile = case de la carte ; hide_if = drapeau qui le fait disparaître.
const ENTITIES := [
	{"id": "maelle", "name": "Maëlle l'Ancienne", "kind": "npc", "tile": Vector2i(29, 21), "color": Color(0.45, 0.3, 0.6), "dialogue": "maelle"},
	{"id": "tobin", "name": "Tobin le forgeron", "kind": "npc", "tile": Vector2i(41, 23), "color": Color(0.55, 0.33, 0.18), "dialogue": "tobin"},
	{"id": "lise", "name": "Lise", "kind": "child", "tile": Vector2i(34, 24), "color": Color(0.85, 0.45, 0.5), "dialogue": "lise"},
	{"id": "puits", "name": "le puits", "kind": "well", "tile": Vector2i(31, 23), "dialogue": "puits"},
	{"id": "panneau", "name": "le panneau", "kind": "sign", "tile": Vector2i(31, 16), "dialogue": "panneau"},
	{"id": "chat", "name": "Plume", "kind": "cat", "tile": Vector2i(3, 32), "dialogue": "chat", "hide_if": "chat_trouve"},
	{"id": "gardien", "name": "le Gardien", "kind": "ghost", "tile": Vector2i(9, 4), "dialogue": "gardien"},
	{"id": "esprit", "name": "l'Esprit de la Brume", "kind": "spirit", "tile": Vector2i(30, 8), "dialogue": "esprit"},
	{"id": "autel", "name": "l'autel du Sceau", "kind": "altar", "tile": Vector2i(49, 4), "dialogue": "autel"},
]

var _grid: Array[String] = []
var _map_view: MapView
var _actors: Node2D
var _player: Player
var _interactables: Array = []
var _nearest = null
var _hud: Hud
var _dialogue: DialogueBox
var _fog: Fog


func _ready() -> void:
	_setup_input()

	var w := 0
	for row in MAP:
		w = maxi(w, String(row).length())
	for row in MAP:
		_grid.append(String(row).rpad(w, "#"))

	_map_view = MapView.new()
	_map_view.grid = _grid
	_map_view.tile = TILE
	add_child(_map_view)

	_actors = Node2D.new()
	_actors.y_sort_enabled = true
	add_child(_actors)

	for e in ENTITIES:
		var it := Interactable.new()
		it.id = e["id"]
		it.display_name = e["name"]
		it.kind = e["kind"]
		it.color = e.get("color", Color.WHITE)
		it.dialogue = e["dialogue"]
		it.hide_if = e.get("hide_if", "")
		it.position = _tile_center(e["tile"]) + Vector2(0, 8)
		_actors.add_child(it)
		_interactables.append(it)
		it.refresh()

	_player = Player.new()
	_player.world = self
	_player.position = _tile_center(PLAYER_START) + Vector2(0, 6)
	_actors.add_child(_player)

	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = w * TILE
	cam.limit_bottom = _grid.size() * TILE
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	_player.add_child(cam)
	cam.make_current()

	var fog_layer := CanvasLayer.new()
	fog_layer.layer = 1
	add_child(fog_layer)
	_fog = Fog.new()
	_fog.target = _player
	fog_layer.add_child(_fog)

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 2
	add_child(ui_layer)
	_hud = Hud.new()
	ui_layer.add_child(_hud)
	_dialogue = DialogueBox.new()
	ui_layer.add_child(_dialogue)
	_dialogue.finished.connect(_on_dialogue_finished)

	GameState.changed.connect(_on_state_changed)
	_player.frozen = true
	_hud.show_title()


func _setup_input() -> void:
	_add_action("move_up", [KEY_W, KEY_UP])
	_add_action("move_down", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("interact", [KEY_E, KEY_SPACE, KEY_ENTER])


## Touches physiques : W/A/S/D correspondent à Z/Q/S/D sur un clavier AZERTY.
func _add_action(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _tile_center(t: Vector2i) -> Vector2:
	return Vector2(t.x * TILE + TILE / 2.0, t.y * TILE + TILE / 2.0)


func _solid_tile(tx: int, ty: int) -> bool:
	if ty < 0 or ty >= _grid.size() or tx < 0 or tx >= _grid[ty].length():
		return true
	return _map_view.is_solid_char(_grid[ty][tx])


## Appelé par le joueur : vrai si le rectangle touche un obstacle.
func is_blocked(r: Rect2) -> bool:
	var x0 := int(floor(r.position.x / TILE))
	var x1 := int(floor((r.end.x - 0.01) / TILE))
	var y0 := int(floor(r.position.y / TILE))
	var y1 := int(floor((r.end.y - 0.01) / TILE))
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if _solid_tile(tx, ty):
				return true
	for it in _interactables:
		if it.visible and it.solid_rect().intersects(r):
			return true
	return false


## Appelé par le joueur quand il appuie sur E.
func try_interact() -> void:
	if _nearest == null or _dialogue.is_open():
		return
	var node := Dialogues.entry_for(_nearest.dialogue, GameState)
	if node == "":
		return
	_player.frozen = true
	_hud.set_prompt("")
	_dialogue.start(node)


func _process(_delta: float) -> void:
	var best = null
	var best_d := INTERACT_RANGE
	if not _player.frozen:
		for it in _interactables:
			if not it.visible:
				continue
			var d: float = it.position.distance_to(_player.position)
			if d < best_d:
				best_d = d
				best = it
	if best != _nearest:
		if _nearest != null:
			_nearest.highlighted = false
		_nearest = best
		if _nearest != null:
			_nearest.highlighted = true
	if _nearest == null:
		_hud.set_prompt("")
	else:
		var verb := "Parler à " if _nearest.is_npc() else "Examiner "
		_hud.set_prompt("[E]  " + verb + _nearest.display_name)


func _on_state_changed() -> void:
	for it in _interactables:
		it.refresh()


func _on_dialogue_finished(ending: String) -> void:
	if ending != "":
		_hud.show_ending(ending)
	else:
		_player.frozen = false


func _unhandled_input(event: InputEvent) -> void:
	if _hud.overlay_mode == "":
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _hud.overlay_mode == "title":
			_hud.hide_overlay()
			_player.frozen = false
		else:
			GameState.reset()
			get_tree().reload_current_scene()

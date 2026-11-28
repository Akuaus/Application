extends Control
## Interface : objectif, inventaire, invite d'interaction, notifications,
## écran-titre et écran de fin.

const Dialogues = preload("res://scripts/dialogues.gd")

var overlay_mode := ""   # "", "title" ou "ending"

var _objective: Label
var _inventory: Label
var _prompt: Label
var _toast: Label
var _toast_t := 0.0
var _overlay: ColorRect
var _ov_title: Label
var _ov_text: Label
var _ov_hint: Label
var _t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_objective = _label(18, Color(1.0, 0.92, 0.7))
	_objective.position = Vector2(20, 14)
	_objective.size = Vector2(700, 30)

	_inventory = _label(16, Color(0.85, 0.9, 1.0))
	_inventory.anchor_left = 1.0
	_inventory.anchor_right = 1.0
	_inventory.offset_left = -420
	_inventory.offset_right = -20
	_inventory.offset_top = 14
	_inventory.offset_bottom = 200
	_inventory.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_prompt = _label(18, Color.WHITE)
	_prompt.anchor_right = 1.0
	_prompt.anchor_top = 1.0
	_prompt.anchor_bottom = 1.0
	_prompt.offset_top = -64
	_prompt.offset_bottom = -34
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_toast = _label(20, Color(0.75, 0.9, 1.0))
	_toast.anchor_right = 1.0
	_toast.offset_top = 60
	_toast.offset_bottom = 90
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0

	_build_overlay()

	GameState.changed.connect(_refresh)
	GameState.notified.connect(_on_notified)
	_refresh()


func _label(font_size: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _build_overlay() -> void:
	_overlay = ColorRect.new()
	_overlay.color = Color(0.03, 0.04, 0.08, 0.93)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 28)
	center.add_child(box)

	_ov_title = Label.new()
	_ov_title.add_theme_font_size_override("font_size", 46)
	_ov_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.5))
	_ov_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_ov_title)

	_ov_text = Label.new()
	_ov_text.add_theme_font_size_override("font_size", 20)
	_ov_text.add_theme_color_override("font_color", Color(0.88, 0.9, 0.95))
	_ov_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ov_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ov_text.custom_minimum_size = Vector2(780, 0)
	box.add_child(_ov_text)

	_ov_hint = Label.new()
	_ov_hint.add_theme_font_size_override("font_size", 17)
	_ov_hint.add_theme_color_override("font_color", Color(0.7, 0.8, 1.0))
	_ov_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_ov_hint)
	_overlay.visible = false


func show_title() -> void:
	overlay_mode = "title"
	_ov_title.text = "Le Sceau de Brumeval"
	_ov_text.text = "La brume a envahi la vallée. Voyageur égaré, tu atteins le village de Brumeval au moment où le Sceau qui la retenait se fend.\n\nZQSD / WASD / flèches : se déplacer      E ou Espace : interagir"
	_ov_hint.text = "Appuie sur E pour commencer"
	_overlay.visible = true


func show_ending(id: String) -> void:
	var data: Dictionary = Dialogues.ENDINGS.get(id, {"title": "Fin", "text": ""})
	overlay_mode = "ending"
	_ov_title.text = str(data["title"])
	_ov_text.text = str(data["text"])
	_ov_hint.text = "Fin %d sur 3  —  appuie sur E pour recommencer" % (Dialogues.ENDINGS.keys().find(id) + 1)
	_overlay.visible = true


func hide_overlay() -> void:
	overlay_mode = ""
	_overlay.visible = false


func set_prompt(text: String) -> void:
	_prompt.text = text


func _refresh() -> void:
	var obj := GameState.objective_text()
	if obj == "":
		obj = "Explorer Brumeval et parler à ses habitants"
	_objective.text = "Objectif : " + obj
	var lines: Array[String] = []
	for id in GameState.inventory:
		lines.append(Dialogues.item_name(id))
	_inventory.text = "\n".join(lines)


func _on_notified(text: String) -> void:
	if _toast_t > 0.0 and _toast.text != "":
		_toast.text += "     ·     " + text
	else:
		_toast.text = text
	_toast_t = 2.6


func _process(delta: float) -> void:
	_t += delta
	if _toast_t > 0.0:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t / 0.5, 0.0, 1.0)
	if _overlay.visible:
		_ov_hint.modulate.a = 0.55 + 0.45 * sin(_t * 3.0)

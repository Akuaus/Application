extends Control
## Boîte de dialogue avec effet machine à écrire et choix (clavier ou souris).

signal finished(ending: String)

const Dialogues = preload("res://scripts/dialogues.gd")
const CHARS_PER_SEC := 50.0

var _panel: PanelContainer
var _speaker: Label
var _text: RichTextLabel
var _choices_box: VBoxContainer
var _options: Array = []
var _buttons: Array[Button] = []
var _selected := 0
var _typing := false
var _chars := 0.0
var _full_len := 0
var _pending_end := ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 110
	_panel.offset_right = -110
	_panel.offset_top = -190
	_panel.offset_bottom = -24
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.12, 0.95)
	sb.border_color = Color(0.55, 0.62, 0.82)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 20)
	_speaker.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
	v.add_child(_speaker)

	_text = RichTextLabel.new()
	_text.bbcode_enabled = false
	_text.fit_content = true
	_text.scroll_active = false
	_text.custom_minimum_size = Vector2(0, 56)
	_text.add_theme_font_size_override("normal_font_size", 19)
	_text.add_theme_color_override("default_color", Color(0.92, 0.93, 0.97))
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_text)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 2)
	v.add_child(_choices_box)


func is_open() -> bool:
	return visible


func start(node_id: String) -> void:
	_pending_end = ""
	visible = true
	_show(node_id)


func _show(node_id: String) -> void:
	if node_id == "" or not Dialogues.NODES.has(node_id):
		_close()
		return
	var node: Dictionary = Dialogues.NODES[node_id]
	GameState.apply(node)
	if node.has("end"):
		_pending_end = str(node["end"])

	var who := str(node.get("speaker", ""))
	_speaker.text = who
	_speaker.visible = who != ""
	var body := str(node.get("text", ""))
	_text.text = body
	_full_len = body.length()
	_chars = 0.0
	_text.visible_characters = 0
	_typing = true

	_options.clear()
	for c in node.get("choices", []):
		if GameState.check(c):
			_options.append(c)
	if _options.is_empty():
		var nxt := str(node.get("next", ""))
		var label := "Continuer" if (nxt != "" or _pending_end != "") else "Fermer"
		_options.append({"text": label, "next": nxt})
	_clear_buttons()


func _process(delta: float) -> void:
	if not visible or not _typing:
		return
	_chars += delta * CHARS_PER_SEC
	_text.visible_characters = int(_chars)
	if int(_chars) >= _full_len:
		_finish_typing()


func _finish_typing() -> void:
	_typing = false
	_text.visible_characters = -1
	for i in _options.size():
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(_choose.bind(i))
		b.mouse_entered.connect(_select.bind(i))
		_choices_box.add_child(b)
		_buttons.append(b)
	_select(0)


func _clear_buttons() -> void:
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	_selected = 0


func _select(i: int) -> void:
	if _buttons.is_empty():
		return
	_selected = clampi(i, 0, _buttons.size() - 1)
	for j in _buttons.size():
		var b := _buttons[j]
		var txt := str(_options[j].get("text", ""))
		if j == _selected:
			b.text = "»  " + txt
			b.add_theme_color_override("font_color", Color(1.0, 0.86, 0.5))
			b.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.5))
		else:
			b.text = "    " + txt
			b.add_theme_color_override("font_color", Color(0.75, 0.78, 0.86))
			b.add_theme_color_override("font_hover_color", Color(0.75, 0.78, 0.86))


func _choose(i: int) -> void:
	if _typing or i < 0 or i >= _options.size():
		return
	var opt: Dictionary = _options[i]
	GameState.apply(opt)
	var nxt := str(opt.get("next", ""))
	if nxt == "":
		_close()
	else:
		_show(nxt)


func _close() -> void:
	_clear_buttons()
	_options.clear()
	_typing = false
	visible = false
	var e := _pending_end
	_pending_end = ""
	finished.emit(e)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _typing:
			_finish_typing()
		else:
			_choose(_selected)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		get_viewport().set_input_as_handled()
		_select(wrapi(_selected - 1, 0, _buttons.size()))
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		get_viewport().set_input_as_handled()
		_select(wrapi(_selected + 1, 0, _buttons.size()))

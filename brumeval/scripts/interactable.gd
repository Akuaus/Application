extends Node2D
## Personnage ou objet avec lequel le joueur peut interagir.
## La position du nœud correspond à ses « pieds » (utile pour le tri en Y).

var id := ""
var display_name := ""
var kind := "npc"          # npc, child, ghost, spirit, cat, well, sign, altar
var color := Color.WHITE
var dialogue := ""
var hide_if := ""
var highlighted := false

var _t := 0.0


func is_npc() -> bool:
	return kind in ["npc", "child", "ghost", "spirit", "cat"]


func solid_rect() -> Rect2:
	return Rect2(position - Vector2(12, 10), Vector2(24, 14))


func refresh() -> void:
	visible = hide_if == "" or not GameState.has_flag(hide_if)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	match kind:
		"npc":
			_shadow(12)
			_person(1.0)
		"child":
			_shadow(9)
			_person(0.78)
		"ghost":
			_ghost()
		"spirit":
			_spirit()
		"cat":
			_cat()
		"well":
			_well()
		"sign":
			_sign()
		"altar":
			_altar()
	if highlighted:
		var y := -58.0 + sin(_t * 4.0) * 3.0
		if kind in ["cat", "well", "sign", "altar"]:
			y += 18.0
		var pts := PackedVector2Array([Vector2(0, y - 8), Vector2(6, y), Vector2(0, y + 8), Vector2(-6, y)])
		draw_colored_polygon(pts, Color(1.0, 0.85, 0.35))


func _shadow(w: float) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, w, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _person(s: float) -> void:
	var robe := PackedVector2Array([
		Vector2(-11, 0) * s, Vector2(11, 0) * s, Vector2(7, -26) * s, Vector2(-7, -26) * s,
	])
	draw_colored_polygon(robe, color)
	draw_line(Vector2(-7, -26) * s, Vector2(-11, 0) * s, color.darkened(0.3), 2.0)
	draw_line(Vector2(7, -26) * s, Vector2(11, 0) * s, color.darkened(0.3), 2.0)
	draw_circle(Vector2(0, -33) * s, 8.0 * s, Color(0.93, 0.78, 0.64))
	draw_circle(Vector2(-3, -34) * s, 1.3, Color(0.15, 0.1, 0.1))
	draw_circle(Vector2(3, -34) * s, 1.3, Color(0.15, 0.1, 0.1))
	draw_arc(Vector2(0, -35) * s, 8.5 * s, PI, TAU, 12, color.darkened(0.45), 4.0 * s)


func _ghost() -> void:
	var bob := sin(_t * 2.0) * 3.0
	var c := Color(0.75, 0.85, 1.0, 0.55 + 0.1 * sin(_t * 3.0))
	var pts := PackedVector2Array()
	for i in 9:
		var a := PI + PI * float(i) / 8.0
		pts.append(Vector2(cos(a) * 13.0, -30.0 + sin(a) * 13.0 + bob))
	for i in 7:
		var xx := 13.0 - float(i) * 26.0 / 6.0
		pts.append(Vector2(xx, -2.0 + bob + (4.0 if i % 2 == 0 else 0.0)))
	draw_colored_polygon(pts, c)
	draw_circle(Vector2(-5, -32 + bob), 2.5, Color(0.1, 0.15, 0.3))
	draw_circle(Vector2(5, -32 + bob), 2.5, Color(0.1, 0.15, 0.3))


func _spirit() -> void:
	for i in 6:
		var a := _t * 0.8 + float(i) * TAU / 6.0
		var off := Vector2(cos(a) * 14.0, sin(a) * 6.0 - 22.0)
		draw_circle(off, 7.0, Color(0.6, 0.8, 1.0, 0.25))
	draw_circle(Vector2(0, -24 + sin(_t * 1.5) * 2.0), 9.0, Color(0.85, 0.95, 1.0, 0.85))
	draw_circle(Vector2(0, -24 + sin(_t * 1.5) * 2.0), 14.0, Color(0.7, 0.85, 1.0, 0.25))


func _cat() -> void:
	_shadow(8)
	var g := Color(0.55, 0.55, 0.58)
	draw_circle(Vector2(0, -6), 7.0, g)
	draw_circle(Vector2(5, -13), 5.0, g)
	draw_colored_polygon(PackedVector2Array([Vector2(2, -16), Vector2(4, -22), Vector2(6, -16)]), g)
	draw_colored_polygon(PackedVector2Array([Vector2(6, -16), Vector2(9, -21), Vector2(10, -14)]), g)
	draw_circle(Vector2(4, -13), 1.2, Color(0.9, 0.9, 0.3))
	draw_circle(Vector2(7, -13), 1.2, Color(0.9, 0.9, 0.3))
	draw_line(Vector2(-6, -4), Vector2(-12, -10 + sin(_t * 3.0) * 2.0), g, 2.5)


func _well() -> void:
	_shadow(16)
	draw_circle(Vector2(0, -8), 14.0, Color(0.45, 0.45, 0.48))
	draw_circle(Vector2(0, -8), 9.0, Color(0.1, 0.13, 0.2))
	draw_line(Vector2(-13, -8), Vector2(-13, -34), Color(0.35, 0.24, 0.14), 3.0)
	draw_line(Vector2(13, -8), Vector2(13, -34), Color(0.35, 0.24, 0.14), 3.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-18, -32), Vector2(18, -32), Vector2(0, -44)]), Color(0.5, 0.2, 0.15))


func _sign() -> void:
	draw_line(Vector2(0, 0), Vector2(0, -20), Color(0.35, 0.24, 0.14), 3.0)
	draw_rect(Rect2(Vector2(-13, -30), Vector2(26, 13)), Color(0.55, 0.4, 0.24))
	draw_line(Vector2(-9, -25), Vector2(9, -25), Color(0.3, 0.2, 0.1), 1.5)
	draw_line(Vector2(-9, -21), Vector2(5, -21), Color(0.3, 0.2, 0.1), 1.5)


func _altar() -> void:
	_shadow(18)
	draw_rect(Rect2(Vector2(-18, -22), Vector2(36, 22)), Color(0.5, 0.5, 0.55))
	draw_rect(Rect2(Vector2(-20, -26), Vector2(40, 6)), Color(0.6, 0.6, 0.65))
	draw_line(Vector2(-4, -20), Vector2(2, -10), Color(0.25, 0.25, 0.3), 1.5)
	draw_line(Vector2(2, -10), Vector2(-2, -2), Color(0.25, 0.25, 0.3), 1.5)
	var n := GameState.eclat_count()
	for i in 3:
		var at := Vector2(-12 + i * 12, -23)
		if i < n:
			draw_circle(at, 4.0 + sin(_t * 3.0 + i) * 0.8, Color(0.55, 0.8, 1.0))
		else:
			draw_circle(at, 3.0, Color(0.2, 0.2, 0.25))

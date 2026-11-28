extends Node2D
## Dessine la carte ASCII tuile par tuile (aucune image : tout est en code).
##
## .  herbe        f  fleurs       ,  chemin       _  dalles
## ~  eau          =  pont         T  arbre        #  forêt dense
## H  maison       D  porte        R  pierre des ruines
## o  rocher

const SOLID := "#T~HDRo"

var grid: Array[String] = []
var tile := 32


func is_solid_char(c: String) -> bool:
	return SOLID.contains(c)


func char_at(x: int, y: int) -> String:
	if y < 0 or y >= grid.size() or x < 0 or x >= grid[y].length():
		return "#"
	return grid[y][x]


func _draw() -> void:
	for y in grid.size():
		for x in grid[y].length():
			_draw_tile(x, y, grid[y][x])


func _hash(x: int, y: int) -> float:
	var h := int(x * 73856093) ^ int(y * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return float(absi(h) % 1000) / 1000.0


func _draw_tile(x: int, y: int, c: String) -> void:
	var p := Vector2(x * tile, y * tile)
	var r := Rect2(p, Vector2(tile, tile))
	var v := _hash(x, y)
	var grass := Color(0.24, 0.36, 0.22).lerp(Color(0.28, 0.41, 0.25), v)
	match c:
		".":
			draw_rect(r, grass)
			if v > 0.7:
				_tuft(p + Vector2(8 + v * 14, 20), Color(0.33, 0.48, 0.29))
		"f":
			draw_rect(r, grass)
			var cols := [Color(0.9, 0.85, 0.5), Color(0.85, 0.6, 0.8), Color(0.95, 0.95, 0.95)]
			for i in 3:
				var o := Vector2(6 + fmod(v * 97.0 * (i + 1), 20.0), 6 + fmod(v * 53.0 * (i + 2), 20.0))
				draw_circle(p + o, 2.5, cols[i])
		",":
			draw_rect(r, Color(0.52, 0.45, 0.33).lerp(Color(0.57, 0.49, 0.36), v))
			draw_circle(p + Vector2(6 + v * 18, 10 + v * 12), 1.6, Color(0.42, 0.36, 0.27))
			draw_circle(p + Vector2(24 - v * 10, 24 - v * 8), 1.3, Color(0.42, 0.36, 0.27))
		"_":
			draw_rect(r, Color(0.42, 0.43, 0.46).lerp(Color(0.47, 0.48, 0.5), v))
			draw_rect(Rect2(p + Vector2(1, 1), Vector2(tile - 2, tile - 2)), Color(0.33, 0.34, 0.37), false, 1.0)
		"~":
			draw_rect(r, Color(0.16, 0.27, 0.42).lerp(Color(0.18, 0.31, 0.47), v))
			draw_line(p + Vector2(4 + v * 8, 12), p + Vector2(14 + v * 8, 12), Color(0.35, 0.5, 0.68), 1.5)
			draw_line(p + Vector2(14, 24 - v * 4), p + Vector2(24, 24 - v * 4), Color(0.3, 0.45, 0.62), 1.5)
		"=":
			draw_rect(r, Color(0.16, 0.27, 0.42))
			draw_rect(r, Color(0.5, 0.36, 0.22))
			for i in 4:
				draw_line(p + Vector2(0, i * 8 + 1), p + Vector2(tile, i * 8 + 1), Color(0.38, 0.26, 0.15), 1.5)
			if char_at(x - 1, y) != "=":
				draw_rect(Rect2(p, Vector2(4, tile)), Color(0.33, 0.22, 0.12))
			if char_at(x + 1, y) != "=":
				draw_rect(Rect2(p + Vector2(tile - 4, 0), Vector2(4, tile)), Color(0.33, 0.22, 0.12))
		"T":
			draw_rect(r, grass)
			_tree(p, v, Color(0.13, 0.27, 0.16), Color(0.17, 0.33, 0.19))
		"#":
			draw_rect(r, Color(0.12, 0.2, 0.13))
			_tree(p, v, Color(0.08, 0.17, 0.1), Color(0.11, 0.22, 0.13))
		"H", "D":
			_house(x, y, p, c == "D")
		"R":
			draw_rect(r, Color(0.36, 0.37, 0.4))
			draw_rect(Rect2(p + Vector2(2, 2), Vector2(13, 12)), Color(0.46, 0.47, 0.5))
			draw_rect(Rect2(p + Vector2(17, 2), Vector2(13, 12)), Color(0.43, 0.44, 0.47))
			draw_rect(Rect2(p + Vector2(2, 17), Vector2(20, 13)), Color(0.44, 0.45, 0.48))
			if v > 0.5:
				draw_circle(p + Vector2(8 + v * 10, 28), 4.0, Color(0.27, 0.4, 0.24))
		"o":
			draw_rect(r, grass)
			draw_circle(p + Vector2(16, 18), 11.0, Color(0.4, 0.4, 0.42))
			draw_circle(p + Vector2(13, 15), 5.0, Color(0.52, 0.52, 0.55))
		_:
			draw_rect(r, grass)


func _tuft(at: Vector2, col: Color) -> void:
	draw_line(at, at + Vector2(-3, -6), col, 1.5)
	draw_line(at, at + Vector2(0, -7), col, 1.5)
	draw_line(at, at + Vector2(3, -6), col, 1.5)


func _tree(p: Vector2, v: float, dark: Color, light: Color) -> void:
	draw_rect(Rect2(p + Vector2(13, 20), Vector2(6, 11)), Color(0.3, 0.2, 0.12))
	draw_circle(p + Vector2(16, 26), 9.0, Color(0, 0, 0, 0.18))
	draw_circle(p + Vector2(16, 14), 13.0, dark)
	draw_circle(p + Vector2(12 + v * 3, 11), 7.0, light)
	draw_circle(p + Vector2(20, 15 - v * 3), 5.0, light)


func _house(x: int, y: int, p: Vector2, door: bool) -> void:
	var above := char_at(x, y - 1)
	var is_roof := above != "H" and above != "D"
	var r := Rect2(p, Vector2(tile, tile))
	if is_roof:
		draw_rect(r, Color(0.55, 0.2, 0.16))
		for i in 4:
			draw_line(p + Vector2(0, i * 8 + 4), p + Vector2(tile, i * 8 + 4), Color(0.44, 0.15, 0.12), 2.0)
		return
	draw_rect(r, Color(0.62, 0.52, 0.38))
	draw_line(p + Vector2(0, 31), p + Vector2(tile, 31), Color(0.45, 0.37, 0.26), 2.0)
	if door:
		draw_rect(Rect2(p + Vector2(8, 6), Vector2(16, 26)), Color(0.34, 0.22, 0.13))
		draw_circle(p + Vector2(20, 20), 1.8, Color(0.85, 0.75, 0.4))
	elif _hash(x, y) > 0.45:
		draw_rect(Rect2(p + Vector2(9, 9), Vector2(14, 12)), Color(0.95, 0.82, 0.45))
		draw_line(p + Vector2(16, 9), p + Vector2(16, 21), Color(0.35, 0.25, 0.15), 2.0)

extends Node2D
## Le voyageur. La position correspond à ses pieds.

const SPEED := 150.0
const HALF := Vector2(9, 6)   # demi-taille de la boîte de collision (aux pieds)

var world = null              # main.gd : fournit is_blocked() et try_interact()
var frozen := true
var facing := Vector2.DOWN

var _moving := false
var _walk_t := 0.0


func _physics_process(delta: float) -> void:
	_moving = false
	if not frozen:
		var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if dir != Vector2.ZERO:
			_moving = true
			facing = dir
			var motion := dir * SPEED * delta
			_try_move(Vector2(motion.x, 0))
			_try_move(Vector2(0, motion.y))
			_walk_t += delta * 10.0
	queue_redraw()


func _try_move(m: Vector2) -> void:
	if m == Vector2.ZERO:
		return
	var np := position + m
	if world == null or not world.is_blocked(Rect2(np - HALF, HALF * 2.0)):
		position = np


func _unhandled_input(event: InputEvent) -> void:
	if frozen or world == null:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		world.try_interact()


func _draw() -> void:
	var step := sin(_walk_t) * 2.5 if _moving else 0.0
	# ombre
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# jambes
	draw_line(Vector2(-4, -8), Vector2(-4 + step, 0), Color(0.2, 0.17, 0.15), 3.0)
	draw_line(Vector2(4, -8), Vector2(4 - step, 0), Color(0.2, 0.17, 0.15), 3.0)
	# cape
	var cape := Color(0.2, 0.42, 0.5)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -6), Vector2(10, -6), Vector2(7, -27), Vector2(-7, -27),
	]), cape)
	# tête
	draw_circle(Vector2(0, -33), 8.0, Color(0.93, 0.78, 0.64))
	draw_arc(Vector2(0, -34), 8.5, PI, TAU, 12, Color(0.35, 0.22, 0.12), 4.0)
	if facing.y > -0.5:
		var ex := clampf(facing.x, -1.0, 1.0) * 3.0
		draw_circle(Vector2(-3 + ex, -33), 1.3, Color(0.1, 0.1, 0.1))
		draw_circle(Vector2(3 + ex, -33), 1.3, Color(0.1, 0.1, 0.1))
	# lanterne
	if GameState.has_item("lanterne"):
		var side := 1.0 if facing.x >= 0.0 else -1.0
		var at := Vector2(12 * side, -14 + step * 0.5)
		draw_line(at + Vector2(0, -8), at + Vector2(0, -4), Color(0.3, 0.3, 0.3), 1.5)
		draw_circle(at, 9.0, Color(1.0, 0.85, 0.45, 0.18))
		draw_rect(Rect2(at - Vector2(3, 4), Vector2(6, 8)), Color(1.0, 0.85, 0.45))

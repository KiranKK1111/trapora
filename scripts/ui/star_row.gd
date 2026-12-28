class_name StarRow
extends Control
## Up to three stars that light up one after another.

const COUNT: int = 3
const RADIUS: float = 30.0
const SPACING: float = 86.0
const FULL := Color(1.0, 0.8, 0.36)
const EMPTY := Color(0.95, 0.92, 0.86, 0.3)
const POP_TIME: float = 0.4
const POP_DELAY: float = 0.32

var _stars: int = 0
var _time: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(SPACING * COUNT, RADIUS * 2.4)


func show_stars(stars: int) -> void:
	_stars = stars
	_time = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for index: int in COUNT:
		var at := Vector2(size.x * 0.5 + (index - 1) * SPACING, size.y * 0.5 - (6.0 if index == 1 else 0.0))
		_draw_star(at, RADIUS, EMPTY, false)
		var share: float = clampf((_time - 0.25 - index * POP_DELAY) / POP_TIME, 0.0, 1.0)
		if index < _stars and share > 0.0:
			var eased: float = 1.0 - pow(1.0 - share, 3.0)
			draw_circle(at, RADIUS * 1.5, Color(FULL, 0.12 * eased), true, -1.0, true)
			_draw_star(at, RADIUS * lerpf(1.35, 1.0, eased), Color(FULL, eased), true)


## A star with five sharp points: a line while it is not won, and a light when it is.
func _draw_star(at: Vector2, radius: float, color: Color, is_full: bool) -> void:
	var outline := PackedVector2Array()
	for index: int in 10:
		outline.append(at + Vector2.from_angle(TAU * index / 10.0 - PI * 0.5) * radius * (1.0 if index % 2 == 0 else 0.44))
	if is_full:
		draw_colored_polygon(outline, color)
	else:
		outline.append(outline[0])
		draw_polyline(outline, color, 1.5, true)

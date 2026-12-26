class_name StarRow
extends Control
## Up to three stars that pop in one after another.

const COUNT: int = 3
const RADIUS: float = 44.0
const SPACING: float = 118.0
const FULL := Color("ffc861")
const EDGE := Color("b8692a")
const EMPTY := Color(1.0, 1.0, 1.0, 0.13)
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
		var at := Vector2(size.x * 0.5 + (index - 1) * SPACING, size.y * 0.5 - (8.0 if index == 1 else 0.0))
		_draw_star(at, RADIUS, EMPTY, Color.TRANSPARENT, 0.0)
		var share: float = clampf((_time - 0.25 - index * POP_DELAY) / POP_TIME, 0.0, 1.0)
		if index < _stars and share > 0.0:
			var grown: float = Tween.interpolate_value(0.0, 1.0, share, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
			_draw_star(at, RADIUS * grown * (1.0 + 0.03 * sin(_time * 3.0 + index)), FULL, EDGE, (1.0 - share) * 1.6)


func _draw_star(at: Vector2, radius: float, color: Color, edge: Color, turn: float) -> void:
	var outline := PackedVector2Array()
	for index: int in 30:
		var angle: float = TAU * index / 30.0
		outline.append(at + Vector2.from_angle(angle - PI * 0.5 + turn) * radius * (0.78 + 0.22 * cos(angle * 5.0)))
	draw_colored_polygon(outline, color)
	if edge.a > 0.0:
		outline.append(outline[0])
		draw_polyline(outline, edge, 5.0, true)

class_name LapBar
extends Control
## A small path with one lantern per lap, showing how far the player has come.

const DOT: float = 9.0
const GAP: float = 46.0
const LINE: float = 5.0
const DONE := Color("ffc861")
const SHADE := Color("2c2850")
const OPEN := Color(1.0, 1.0, 1.0, 0.32)

var _laps: int = 1
var _lap: int = 0


func set_laps(laps: int) -> void:
	_laps = laps
	custom_minimum_size = Vector2((laps - 1) * GAP + DOT * 4.0, DOT * 4.0)
	queue_redraw()


func set_lap(lap: int) -> void:
	_lap = lap
	queue_redraw()


func _draw() -> void:
	var y: float = size.y * 0.5
	# A dark path below, so that the bar is readable on a bright sky.
	draw_line(Vector2(DOT * 2.0, y), Vector2(DOT * 2.0 + (_laps - 1) * GAP, y), SHADE, LINE + 8.0)
	for index: int in _laps:
		draw_circle(Vector2(DOT * 2.0 + index * GAP, y), DOT + 5.0, SHADE, true, -1.0, true)
	for index: int in _laps:
		var x: float = DOT * 2.0 + index * GAP
		if index + 1 < _laps:
			draw_line(Vector2(x, y), Vector2(x + GAP, y), DONE if index < _lap else OPEN, LINE)
		if index == _lap:
			draw_circle(Vector2(x, y), DOT * 1.8, Color(DONE, 0.35), true, -1.0, true)
		draw_circle(Vector2(x, y), DOT if index != _lap else DOT * 1.15, DONE if index <= _lap else OPEN.lerp(Color(0.2, 0.18, 0.3), 0.6), true, -1.0, true)

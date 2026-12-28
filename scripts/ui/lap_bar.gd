class_name LapBar
extends Control
## A small path with one lantern per lap, showing how far the player has come.

const DOT: float = 5.0
const GAP: float = 34.0
const LINE: float = 1.5
const DONE := Color(1.0, 0.8, 0.36)
const OPEN := Color(0.95, 0.92, 0.86, 0.4)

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
	for index: int in _laps:
		var x: float = DOT * 2.0 + index * GAP
		if index + 1 < _laps:
			draw_line(Vector2(x + DOT + 3.0, y), Vector2(x + GAP - DOT - 3.0, y), DONE if index < _lap else OPEN, LINE, true)
		if index <= _lap:
			if index == _lap:
				draw_circle(Vector2(x, y), DOT * 2.2, Color(DONE, 0.22), true, -1.0, true)
			draw_circle(Vector2(x, y), DOT, DONE, true, -1.0, true)
		else:
			draw_circle(Vector2(x, y), DOT, OPEN, false, 1.5, true)

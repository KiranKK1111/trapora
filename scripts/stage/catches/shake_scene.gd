class_name ShakeScene
extends CatchScene
## A shark or a pike: it grabs the hero across the body, throws its head from side to side, and carries its catch away.

const GRAB: float = 0.12

var _way: float
var _lunge: Vector2


func _begin() -> void:
	length = 1.6
	prey.layer = 1
	_view.raise_to(BACK)
	_way = (_view.model as HunterModel).way
	_lunge = _start - _get_mouth()


func _act(_delta: float) -> void:
	var rage: float = _part(GRAB, 0.26) * (1.0 - _part(0.82, 0.98))
	var away: float = maxf(time - 0.95, 0.0)
	_view.opening = 1.0 - _part(GRAB * 0.7, GRAB)
	_view.tilt = 0.3 * sin(time * 24.0) * rage
	_view.lunge = _lunge * _part(0.0, GRAB) + Vector2(_way * (16.0 * sin(time * 12.0) * rage + 900.0 * away * away), 12.0 * sin(time * 24.0 + 1.0) * rage + 90.0 * away)
	_view.modulate.a = 1.0 - _part(1.3, length)
	prey.at = _start.lerp(_get_mouth(), _part(0.0, GRAB)) if time < GRAB else _get_mouth()
	prey.turn = _way * 1.25 * _part(0.02, 0.2) + _view.tilt * 1.5 + 0.12 * sin(time * 24.0 - 0.9) * rage
	prey.struggle = 1.0 - _part(0.55, 0.85)
	prey.color = Color(_theme.water_deep, 0.5 * _part(1.0, length))
	prey.alpha = 1.0 - _part(1.3, length)
	_say(&"bite", GRAB)
	_say(&"stroke", 0.4)
	_say(&"lost", 0.7)
	_say(&"swoosh", 0.95)


func _get_mouth() -> Vector2:
	return (_view as HunterView).get_mouth()


func _draw() -> void:
	_draw_air(_start, GRAB, 22)

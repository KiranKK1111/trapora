class_name SwallowScene
extends CatchScene
## Head first into a mouth that is hardly large enough. The legs kick for a while, and then it closes.

## The mouth, from the middle of whoever eats, and how large the hero is in there.
var _mouth: Vector2
var _fit: float
var _over: Vector2


func _init(mouth: Vector2, fit: float) -> void:
	_mouth = mouth
	_fit = fit


func _begin() -> void:
	length = 1.45
	prey.layer = 1
	_view.raise_to(BACK)
	_over = _view.model.rect.get_center() + _mouth


func _act(_delta: float) -> void:
	var up: float = _part(0.0, 0.26)
	var down: float = _part(0.24, 0.36) * 0.45 + _part(0.75, 1.05) * 0.55
	var gulp: float = _part(0.24, 0.36) * (1.0 - _part(1.0, 1.15))
	_view.opening = 1.0 - _part(0.9, 1.05)
	_view.growth = 1.0 + 0.05 * sin(time * 26.0) * gulp + 0.2 * _part(0.95, 1.08) * exp(-maxf(time - 1.08, 0.0) * 6.0) * (0.6 + 0.4 * cos((time - 1.08) * 22.0))
	prey.at = _start.lerp(_over - Vector2(0.0, 44.0), up) - Vector2(0.0, 46.0 * sin(up * PI))
	prey.at += Vector2(sin(time * 19.0) * 3.0 * gulp, 56.0 * down)
	prey.turn = -_get_side() * PI * _part(0.03, 0.26) + 0.1 * sin(time * 21.0) * gulp
	prey.stretch = Vector2.ONE * lerpf(1.0, _fit, _part(0.12, 0.4)) * (1.0 - 0.55 * _part(0.75, 1.0))
	prey.struggle = 1.0 - _part(0.75, 0.95)
	prey.alpha = 1.0 - _part(0.94, 1.02)
	_say(&"bite", 0.3)
	_say(&"lost", 0.75)
	_say(&"sink", 1.02)


func _draw() -> void:
	if prey.in_water:
		_draw_air(_over, 0.3, 16)

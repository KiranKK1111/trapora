class_name ShutScene
extends CatchScene
## A giant clam: the hero is inside before the shells close, and nobody hears them knock.


func _begin() -> void:
	length = 1.4
	prey.layer = 0
	_view.raise_to(1)


func _act(_delta: float) -> void:
	var inside: Vector2 = _view.model.rect.get_center() + Vector2(0.0, 2.0)
	var knock: float = maxf(sin((time - 0.35) * 15.0), 0.0) * _part(0.3, 0.36) * (1.0 - _part(0.85, 0.95))
	_view.opening = maxf(1.0 - _part(0.04, 0.2), 0.32 * knock)
	_view.tilt = 0.05 * sin(time * 15.0) * knock
	prey.at = _start.lerp(inside, _part(0.0, 0.16))
	prey.turn = 1.45 * _part(0.0, 0.16)
	prey.stretch = Vector2(0.8, 0.8) * Vector2(1.0 - 0.3 * _part(0.1, 0.2), 1.0)
	prey.struggle = 1.0 - _part(0.7, 0.9)
	prey.alpha = 1.0 - _part(0.9, 1.0)
	_say(&"snap", 0.18)
	_say(&"clank", 0.45)
	_say(&"lost", 0.85)


func _draw() -> void:
	_draw_air(_view.model.rect.get_center() - Vector2(0.0, 20.0), 0.18, 18)

class_name HauntScene
extends CatchScene
## A cold embrace. All colour leaves the hero, and then the hero leaves too.

var _pale: Color


func _init(pale: Color) -> void:
	_pale = pale


func _begin() -> void:
	length = 1.3
	_view.raise_to(FRONT)


func _act(_delta: float) -> void:
	var near: float = _part(0.0, 0.28)
	_view.lunge = (_start - _view.model.rect.get_center()) * near + Vector2(0.0, -70.0 * _part(0.4, length) + 5.0 * sin(time * 6.0))
	_view.growth = 1.0 + 0.35 * near
	prey.at = _start + Vector2(4.0 * sin(time * 5.0), -70.0 * _part(0.4, length))
	prey.turn = 0.16 * sin(time * 3.0) * near
	prey.color = Color(_pale, 0.85 * _part(0.1, 0.6))
	prey.struggle = 1.0 - _part(0.15, 0.6)
	prey.alpha = 1.0 - _part(0.7, length)
	_say(&"ghost", 0.0)
	_say(&"lost", 0.5)


func _draw() -> void:
	for index: int in 16:
		var life: float = fposmod(time * 0.8 + index * 0.17, 1.0)
		var at: Vector2 = prey.at + Vector2(sin(index * 2.4 + time * 2.0) * 44.0, 40.0 - 130.0 * life)
		_soft(self, at, Vector2.ONE * (7.0 + index % 3 * 4.0), Color(_pale, 0.5 * sin(life * PI) * _part(0.1, 0.4)))

class_name BurnScene
extends CatchScene
## Molten rock takes the hero slowly. The hands go under last.

const DEPTH: float = 92.0


func _begin() -> void:
	length = 1.3
	prey.layer = 1


func _act(_delta: float) -> void:
	var share: float = minf(time / 1.05, 1.0)
	prey.at = _start + Vector2(sin(time * 13.0) * 4.0, DEPTH * share * share)
	prey.turn = 0.1 * sin(time * 9.0)
	prey.color = Color(1.0, 0.45, 0.08, 0.55 * _part(0.0, 0.2)).lerp(Color(0.06, 0.02, 0.02, 0.92), _part(0.25, 0.75))
	prey.struggle = 1.0 - _part(0.75, 1.0)
	prey.alpha = 1.0 - _part(1.0, 1.15)
	_say(&"boil", 0.0)
	_say(&"lost", 0.5)
	_say(&"sink", 1.0)


func _draw() -> void:
	var at := Vector2(_start.x, _view.model.rect.position.y + 6.0)
	var heat: float = _part(0.0, 0.12) * (1.0 - _part(1.0, length))
	_soft(self, at - Vector2(0.0, 26.0), Vector2(110.0, 120.0), Color(1.0, 0.5, 0.12, 0.45 * heat))
	# Flames that lick up around the body: broad and red below, narrow and bright above.
	for index: int in 26:
		var life: float = fposmod(time * 1.7 + index * 0.137, 1.0)
		var spot: Vector2 = at + Vector2(sin(index * 2.4) * 34.0 * (1.0 - life * 0.6) + sin(time * 9.0 + index) * 5.0, -118.0 * life)
		var tint: Color = Color(1.0, 0.88, 0.45).lerp(Color(0.95, 0.25, 0.05), smoothstep(0.0, 0.6, life)).lerp(Color(0.16, 0.1, 0.1), smoothstep(0.55, 1.0, life))
		_soft(self, spot, Vector2(17.0, 24.0) * (1.15 - 0.6 * life), Color(tint, 0.55 * heat * (1.0 - life * life)))
	for index: int in 14:
		var life: float = fposmod(time * 0.9 + index * 0.21, 1.0)
		_soft(self, at + Vector2(sin(index * 5.0) * 50.0 + 24.0 * sin(life * 5.0 + index), -190.0 * life), Vector2.ONE * 5.0, Color(1.0, 0.7, 0.25, heat * (1.0 - life)))

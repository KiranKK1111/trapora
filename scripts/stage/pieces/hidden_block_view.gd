class_name HiddenBlockView
extends PieceView
## Nothing at all, apart from a tiny glint now and then, until a head finds it.

const POP_TIME: float = 0.18
const GLINT_EVERY: float = 3.4

var _shown_for: float = 0.0


func sync(delta: float) -> void:
	_shown_for = _shown_for + delta if (model as HiddenBlockModel).is_revealed else 0.0
	super(delta)


func _draw() -> void:
	var middle: Vector2 = model.rect.size * 0.5
	if not (model as HiddenBlockModel).is_revealed:
		var glint: float = 1.0 - absf(fposmod(_time, GLINT_EVERY) - 0.2) / 0.2
		if glint > 0.0:
			for turn: int in 2:
				var ray: Vector2 = Vector2.RIGHT.rotated(turn * PI * 0.5) * 9.0 * glint
				draw_line(middle - ray, middle + ray, Color(1.0, 1.0, 1.0, 0.55 * glint), 2.0, true)
		return
	var jump: float = clampf(1.0 - _shown_for / POP_TIME, 0.0, 1.0)
	Sculpture.draw(self, &"block", 0, Transform2D(0.0, Vector2.ONE * (1.0 + jump * 0.2), 0.0, middle - Vector2(0.0, jump * 16.0)), 31.0, _get_stone(0.45))

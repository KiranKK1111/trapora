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
	draw_set_transform(middle - Vector2(0.0, jump * 16.0), 0.0, Vector2.ONE * (1.0 + jump * 0.2))
	var block := PackedVector2Array([Vector2(-23.0, -30.0), Vector2(23.0, -30.0), Vector2(30.0, -23.0), Vector2(30.0, 23.0), Vector2(23.0, 30.0),
			Vector2(-23.0, 30.0), Vector2(-30.0, 23.0), Vector2(-30.0, -23.0)])
	draw_polygon(block, OrganicShape.vertical_gradient(block, _theme.stone.lightened(0.5), _theme.stone, -30.0, 30.0))
	draw_line(Vector2(-22.0, -27.0), Vector2(22.0, -27.0), _theme.stone.lightened(0.8), 3.0, true)
	var dark: Color = _theme.stone.darkened(0.65)
	# It enjoyed that.
	for side: float in [-1.0, 1.0]:
		draw_arc(Vector2(side * 10.0, -3.0), 5.0, PI * 1.1, PI * 1.9, 8, dark, 3.0, true)
	draw_arc(Vector2(0.0, 5.0), 9.0, PI * 0.1, PI * 0.9, 12, dark, 3.0, true)
	draw_set_transform(Vector2.ZERO)

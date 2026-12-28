@abstract
class_name FoeView
extends PieceView
## Shared by all creatures: they flatten and fade when somebody lands on them.

const SQUASH_TIME: float = 0.4

var _squashed_for: float = 0.0


func sync(delta: float) -> void:
	_squashed_for = _squashed_for + delta if (model as FoeModel).is_squashed else 0.0
	self_modulate.a = clampf(1.0 - _squashed_for / SQUASH_TIME, 0.0, 1.0)
	super(delta)


## Draws one cell of a sculpted sheet, standing in the middle of the piece. [param side] is where it looks.
func _draw_body(sheet: StringName, cell: int, unit: float, side: float, stretch := Vector2.ONE, lift: float = 0.0, turn: float = 0.0) -> void:
	var size: Vector2 = model.rect.size
	var flat: Vector2 = Vector2(1.3, 0.3) if (model as FoeModel).is_squashed else stretch
	Sculpture.draw(self, sheet, cell, Transform2D(turn, flat * Vector2(side, 1.0), 0.0, Vector2(size.x * 0.5, size.y - lift)), unit, _get_light())


func _draw_shadow(half: float) -> void:
	Sculpture.draw_shadow(self, Vector2(model.rect.size.x * 0.5, model.rect.size.y + 1.0), half)

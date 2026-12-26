@abstract
class_name FoeView
extends PieceView
## Shared by all creatures: they flatten and fade when somebody lands on them.

const SQUASH_TIME: float = 0.4
const EYE_WHITE := Color(1.0, 0.97, 0.85)
const PUPIL := Color(0.12, 0.08, 0.16)

var _squashed_for: float = 0.0


func sync(delta: float) -> void:
	_squashed_for = _squashed_for + delta if (model as FoeModel).is_squashed else 0.0
	self_modulate.a = clampf(1.0 - _squashed_for / SQUASH_TIME, 0.0, 1.0)
	super(delta)


## Puts the drawing origin at the middle of the feet and flattens a squashed body.
func _begin_body(stretch := Vector2.ONE) -> void:
	var size: Vector2 = model.rect.size
	var flat: Vector2 = Vector2(1.3, 0.3) if (model as FoeModel).is_squashed else stretch
	draw_set_transform(Vector2(size.x * 0.5, size.y), 0.0, flat)


func _draw_shadow(width: float) -> void:
	draw_colored_polygon(OrganicShape.ellipse(Vector2(0.0, 1.0), Vector2(width, 4.0)), Color(0.02, 0.02, 0.08, 0.35))


func _draw_eye(at: Vector2, radius: float, look: Vector2, is_angry: bool, side: float) -> void:
	draw_circle(at, radius, EYE_WHITE, true, -1.0, true)
	draw_circle(at + look * radius * 0.4, radius * 0.5, PUPIL, true, -1.0, true)
	if is_angry:
		draw_line(at + Vector2(-side * radius * 1.1, -radius * 0.5), at + Vector2(side * radius * 1.0, -radius * 1.35), _theme.thorn_base.darkened(0.5), 3.0, true)


func _draw_solid(shape: PackedVector2Array, light: Color, dark: Color, top: float, bottom: float) -> void:
	draw_polygon(shape, OrganicShape.vertical_gradient(shape, light, dark, top, bottom))
	var closed: PackedVector2Array = shape.duplicate()
	closed.append(shape[0])
	draw_polyline(closed, dark.darkened(0.45), 2.4, true)

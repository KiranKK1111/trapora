class_name SpitterView
extends FoeView
## A plant with puffed cheeks. It swells up before it spits.

const SWELL_TIME: float = 0.5


func _draw() -> void:
	var spitter: SpitterModel = model
	if spitter.has_seed():
		_draw_seed(spitter)
	var left: float = spitter.spec.period * 0.1 - spitter.since_shot
	var swell: float = clampf(1.0 - left / SWELL_TIME, 0.0, 1.0)
	var recoil: float = clampf(1.0 - spitter.since_shot / 0.2, 0.0, 1.0)
	_begin_body(Vector2(1.0 + swell * 0.14 - recoil * 0.12, 1.0 - swell * 0.05 + recoil * 0.12))
	_draw_shadow(22.0)
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(OrganicShape.tapered(Vector2.ZERO, Vector2(side * 16.0, -14.0), Vector2(side * 32.0, -4.0), 13.0, 1.0, 8), _theme.cover)
	var stem: PackedVector2Array = OrganicShape.tapered(Vector2(3.0, 0.0), Vector2(8.0, -16.0), Vector2(3.0, -32.0), 13.0, 10.0, 8)
	draw_colored_polygon(stem, _theme.cover.darkened(0.2))
	var head: PackedVector2Array = OrganicShape.ellipse(Vector2(2.0, -42.0), Vector2(23.0 + swell * 4.0, 20.0 + swell * 3.0), -0.1, 26)
	_draw_solid(head, _theme.thorn_tip, _theme.thorn_base, -62.0, -22.0)
	for petal: int in 3:
		draw_colored_polygon(OrganicShape.ellipse(Vector2(10.0 + petal * 5.0, -61.0 + petal * 5.0), Vector2(12.0, 5.0), 0.7 - petal * 0.5, 12), _theme.cover_highlight)
	var mouth := Vector2(-20.0 - swell * 3.0, -37.0)
	draw_colored_polygon(OrganicShape.ellipse(mouth, Vector2(8.0, 10.0 - swell * 4.0 + recoil * 4.0), 0.0, 18), _theme.thorn_base.darkened(0.45))
	draw_colored_polygon(OrganicShape.ellipse(mouth + Vector2(-1.0, 0.0), Vector2(5.0, 7.0 - swell * 3.0 + recoil * 4.0), 0.0, 16), PUPIL)
	_draw_eye(Vector2(-6.0, -50.0), 5.4, Vector2(-1.0, 0.3), true, 1.0)
	draw_set_transform(Vector2.ZERO)


func _draw_seed(spitter: SpitterModel) -> void:
	var center: Vector2 = spitter.get_seed().get_center() - model.rect.position
	var turn: float = -spitter.since_shot * 9.0
	for index: int in 6:
		var direction := Vector2.from_angle(turn + TAU * index / 6.0)
		draw_colored_polygon(OrganicShape.tapered(center + direction * 7.0, center + direction * 11.0, center + direction * 18.0, 8.0, 1.0, 3), _theme.thorn_tip)
	var seed_shape: PackedVector2Array = OrganicShape.ellipse(center, Vector2(11.5, 11.5), 0.0, 18)
	_draw_solid(seed_shape, _theme.thorn_tip.lightened(0.15), _theme.thorn_base, center.y - 11.0, center.y + 11.0)

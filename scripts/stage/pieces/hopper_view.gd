class_name HopperView
extends FoeView
## A round frog made of a seed pod. It sinks low just before it hops.


func _draw() -> void:
	var hopper: HopperModel = model
	var side: float = hopper.facing
	var is_up: bool = hopper.hop > 0.0
	var stretch := Vector2(1.0, 1.0)
	if is_up:
		stretch = Vector2(0.9, 1.0 + 0.2 * absf(cos(hopper.hop * PI)))
	else:
		stretch = Vector2(1.04 + 0.04 * sin(_time * 6.0), 0.94 - 0.05 * sin(_time * 6.0))
	_begin_body(stretch)
	if not is_up:
		_draw_shadow(26.0)
	var skin: Color = _theme.thorn_tip.lerp(_theme.mushroom, 0.35)
	for leg: float in [-1.0, 1.0]:
		var knee := Vector2(leg * 21.0, -9.0)
		var toe: Vector2 = Vector2(leg * 25.0, -1.0) if not is_up else Vector2(leg * 14.0 - side * 14.0, 12.0)
		draw_line(Vector2(leg * 12.0, -12.0), knee, skin.darkened(0.35), 8.0, true)
		draw_line(knee, toe, skin.darkened(0.35), 6.0, true)
	var body: PackedVector2Array = OrganicShape.ellipse(Vector2(0.0, -17.0), Vector2(22.0, 17.0), 0.0, 26)
	_draw_solid(body, skin.lightened(0.15), _theme.thorn_base, -34.0, 0.0)
	draw_colored_polygon(OrganicShape.ellipse(Vector2(side * 3.0, -10.0), Vector2(14.0, 8.0), 0.0, 18), skin.lightened(0.45))
	for eye: float in [-1.0, 1.0]:
		var at := Vector2(eye * 9.0 + side * 4.0, -33.0)
		draw_circle(at, 7.6, skin.darkened(0.1), true, -1.0, true)
		_draw_eye(at, 5.2, Vector2(side, -0.3 if is_up else 0.2), false, eye)
	draw_arc(Vector2(side * 5.0, -17.0), 7.0, PI * 0.15, PI * 0.85, 10, PUPIL, 2.4, true)
	draw_set_transform(Vector2.ZERO)

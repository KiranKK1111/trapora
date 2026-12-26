class_name CrawlerView
extends FoeView
## A grumpy beetle. Its back is round and smooth, so it looks safe to jump on.

var _look: float = -1.0


func sync(delta: float) -> void:
	_look = move_toward(_look, (model as CrawlerModel).facing, delta * 9.0)
	super(delta)


func _draw() -> void:
	_begin_body()
	_draw_shadow(27.0)
	for index: int in 3:
		var swing: float = sin(_time * 13.0 + index * 2.1) * 4.0
		var hip := Vector2((index - 1) * 13.0, -8.0)
		draw_line(hip, hip + Vector2(swing, 8.0), _theme.thorn_base.darkened(0.3), 4.0, true)
	var head := Vector2(_look * 21.0, -12.0)
	draw_colored_polygon(OrganicShape.ellipse(head, Vector2(10.0, 9.0), 0.0, 18), _theme.thorn_base.darkened(0.25))
	for side: float in [-1.0, 1.0]:
		var wave: float = sin(_time * 7.0 + side) * 2.0
		draw_line(head + Vector2(_look * 3.0, -7.0), head + Vector2(_look * 13.0 + side * 3.0, -18.0 + wave), _theme.thorn_base.darkened(0.35), 2.4, true)
	var shell := PackedVector2Array()
	for index: int in 21:
		var angle: float = PI + PI * index / 20.0
		shell.append(Vector2(cos(angle) * 25.0, -7.0 + sin(angle) * 29.0))
	_draw_solid(shell, _theme.thorn_tip, _theme.thorn_base, -36.0, -4.0)
	draw_arc(Vector2(-_look * 25.0, -10.0), 26.0, -PI * 0.42 if _look > 0.0 else -PI * 0.95, -PI * 0.05 if _look > 0.0 else -PI * 0.58, 10, _theme.thorn_base, 2.4, true)
	for spot: Vector2 in [Vector2(-10.0, -19.0), Vector2(7.0, -26.0), Vector2(12.0, -14.0)]:
		draw_colored_polygon(OrganicShape.ellipse(spot * Vector2(-_look, 1.0), Vector2(4.4, 3.8), 0.0, 12), _theme.thorn_base.darkened(0.2))
	draw_colored_polygon(OrganicShape.ellipse(Vector2(-5.0, -28.0), Vector2(8.0, 3.2), -0.25, 14), Color(1.0, 1.0, 1.0, 0.5))
	_draw_eye(head + Vector2(_look * 3.0, -2.0), 4.8, Vector2(_look, 0.2), true, -_look)
	draw_set_transform(Vector2.ZERO)

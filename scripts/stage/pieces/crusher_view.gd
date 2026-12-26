class_name CrusherView
extends PieceView
## A stone face. All of them sleep, some only pretend to.

const CHAIN: float = 900.0


func _draw() -> void:
	var crusher: CrusherModel = model
	var size: Vector2 = model.rect.size
	var is_awake: bool = crusher.state != CrusherModel.State.SLEEPING
	var home: float = model.spec.cells.position.y * Playfield.CELL - position.y
	var batch := PolygonBatch.new()
	for side: float in [0.25, 0.75]:
		batch.add_line(Vector2(size.x * side, -CHAIN), Vector2(size.x * side, 6.0), _theme.roots, 7.0)
		for link: int in 12 + ceili(absf(home) / 26.0):
			batch.add(OrganicShape.ellipse(Vector2(size.x * side, -8.0 - link * 26.0), Vector2(6.5, 9.0), 0.0, 10), _theme.stone.darkened(0.15))
	var block := PackedVector2Array([Vector2(10.0, 0.0), Vector2(size.x - 10.0, 0.0), Vector2(size.x, 10.0), Vector2(size.x, size.y - 12.0),
			Vector2(size.x - 8.0, size.y), Vector2(8.0, size.y), Vector2(0.0, size.y - 12.0), Vector2(0.0, 10.0)])
	batch.add_shape(block, OrganicShape.vertical_gradient(block, _theme.stone.lightened(0.34), _theme.stone.darkened(0.3), 0.0, size.y))
	batch.add_line(Vector2(10.0, 3.0), Vector2(size.x - 10.0, 3.0), _theme.stone.lightened(0.65), 4.0)
	batch.add_polyline(PackedVector2Array([Vector2(size.x - 6.0, 24.0), Vector2(size.x - 24.0, 34.0), Vector2(size.x - 18.0, 46.0)]), _theme.stone.darkened(0.5), 3.0)
	# Moss on top, teeth below.
	for index: int in 7:
		batch.add(OrganicShape.ellipse(Vector2(8.0 + index * (size.x - 16.0) / 6.0, 2.0), Vector2(13.0, 5.0 + index * 3 % 5), 0.0, 12), _theme.cover if index % 2 == 0 else _theme.cover_highlight)
	for index: int in 5:
		var x: float = 12.0 + index * (size.x - 24.0) / 4.0
		batch.add(PackedVector2Array([Vector2(x - 11.0, size.y - 3.0), Vector2(x + 11.0, size.y - 3.0), Vector2(x, size.y + 9.0)]), _theme.stone.darkened(0.45))
	batch.draw_on(self)
	_draw_face(size, is_awake, crusher.state == CrusherModel.State.FALLING)


func _draw_face(size: Vector2, is_awake: bool, is_falling: bool) -> void:
	var dark: Color = _theme.stone.darkened(0.72)
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(size.x * 0.5 + side * 25.0, size.y * 0.44)
		if is_awake:
			draw_circle(eye, 13.0, dark, true, -1.0, true)
			draw_circle(eye, 9.0, _theme.door_rim, true, -1.0, true)
			draw_circle(eye + Vector2(0.0, 3.0), 4.0, dark, true, -1.0, true)
			draw_line(eye + Vector2(-side * 15.0, -5.0), eye + Vector2(side * 14.0, -16.0), dark, 6.0, true)
		else:
			draw_arc(eye, 11.0, PI * 0.12, PI * 0.88, 12, dark, 4.0, true)
	var mouth := Vector2(size.x * 0.5, size.y * 0.74)
	if is_awake and (model as CrusherModel).is_joker():
		# It sticks its tongue out.
		draw_colored_polygon(OrganicShape.ellipse(mouth, Vector2(24.0, 12.0), 0.0, 20), dark)
		draw_colored_polygon(OrganicShape.ellipse(mouth + Vector2(0.0, 11.0), Vector2(11.0, 14.0), 0.0, 18), Color("ff7d8d"))
		draw_line(mouth + Vector2(0.0, 4.0), mouth + Vector2(0.0, 18.0), Color("c94a62"), 2.5, true)
	elif is_falling:
		draw_colored_polygon(OrganicShape.ellipse(mouth, Vector2(20.0, 11.0), 0.0, 20), dark)
	else:
		var breath: float = 1.0 + 0.25 * sin(_time * 2.2)
		draw_colored_polygon(OrganicShape.ellipse(mouth, Vector2(9.0, 4.0) * breath, 0.0, 16), dark)

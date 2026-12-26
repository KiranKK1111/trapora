class_name FoodPainter
extends RefCounted
## Draws food. Boxes, food and the creatures that pretend to be food share these pictures.

const OUTLINE := Color("3a2447")
const LEAF := Color("55d38f")


## [param kind] is a food variant. The picture is about 46 pixels wide and centred on [param at].
static func draw(canvas: CanvasItem, kind: StringName, at: Vector2, size: float = 1.0) -> void:
	canvas.draw_set_transform(at, 0.0, Vector2.ONE * size)
	match kind:
		&"berry":
			_draw_berry(canvas)
		&"star":
			_draw_star(canvas)
		&"cupcake":
			_draw_cupcake(canvas)
		&"honey":
			_draw_honey(canvas)
		&"glimmers":
			_draw_glimmer(canvas)
		_:
			_draw_fruit(canvas)
	canvas.draw_set_transform(Vector2.ZERO)


static func _draw_berry(canvas: CanvasItem) -> void:
	for ball: Vector2 in [Vector2(-9.0, 6.0), Vector2(9.0, 6.0), Vector2(0.0, -6.0)]:
		_draw_ball(canvas, ball, Vector2(12.0, 12.0), Color("7fb4ff"), Color("3b3fc4"))
	_draw_leaves(canvas, Vector2(0.0, -18.0))


static func _draw_fruit(canvas: CanvasItem) -> void:
	_draw_ball(canvas, Vector2(0.0, 2.0), Vector2(18.0, 17.0), Color("ffb25e"), Color("ee4f5a"))
	_draw_leaves(canvas, Vector2(0.0, -16.0))


static func _draw_star(canvas: CanvasItem) -> void:
	var outline := PackedVector2Array()
	for index: int in 20:
		# Rounded tips look friendlier than sharp ones, which mean danger here.
		var angle: float = TAU * index / 20.0 - PI * 0.5
		outline.append(Vector2.from_angle(angle) * (16.5 + 5.5 * cos(angle * 5.0 + PI * 2.5)))
	_draw_edge(canvas, outline)
	canvas.draw_polygon(outline, OrganicShape.vertical_gradient(outline, Color("fff6b8"), Color("ffab2e"), -20.0, 20.0))
	for side: float in [-1.0, 1.0]:
		canvas.draw_colored_polygon(OrganicShape.ellipse(Vector2(side * 5.0, 0.0), Vector2(2.2, 4.0), 0.0, 10), OUTLINE)


static func _draw_cupcake(canvas: CanvasItem) -> void:
	var cup := PackedVector2Array([Vector2(-15.0, 3.0), Vector2(15.0, 3.0), Vector2(11.0, 21.0), Vector2(-11.0, 21.0)])
	_draw_edge(canvas, cup)
	canvas.draw_polygon(cup, OrganicShape.vertical_gradient(cup, Color("7fd8ff"), Color("3f7fd8"), 3.0, 21.0))
	for x: float in [-7.0, 0.0, 7.0]:
		canvas.draw_line(Vector2(x * 1.2, 4.0), Vector2(x * 0.9, 20.0), Color(1.0, 1.0, 1.0, 0.45), 2.0, true)
	for layer: Vector2 in [Vector2(2.0, 19.0), Vector2(-7.0, 14.0), Vector2(-15.0, 8.0)]:
		_draw_ball(canvas, Vector2(0.0, layer.x), Vector2(layer.y, 7.5), Color("fff0fa"), Color("ff8fc8"))
	_draw_ball(canvas, Vector2(0.0, -22.0), Vector2(4.6, 4.6), Color("ff8a7a"), Color("d8304a"))


static func _draw_honey(canvas: CanvasItem) -> void:
	_draw_ball(canvas, Vector2(0.0, 4.0), Vector2(18.0, 17.0), Color("ffe27a"), Color("e8902a"))
	var lid: PackedVector2Array = OrganicShape.ellipse(Vector2(0.0, -12.0), Vector2(14.0, 5.5), 0.0, 18)
	_draw_edge(canvas, lid)
	canvas.draw_colored_polygon(lid, Color("fff3d0"))
	var label: PackedVector2Array = OrganicShape.ellipse(Vector2(0.0, 6.0), Vector2(9.0, 8.0), 0.0, 6)
	canvas.draw_colored_polygon(label, Color("fff7e0"))
	canvas.draw_colored_polygon(OrganicShape.ellipse(Vector2(0.0, 6.0), Vector2(4.5, 4.5), 0.0, 6), Color("ffb53a"))
	canvas.draw_colored_polygon(OrganicShape.ellipse(Vector2(-10.0, -2.0), Vector2(2.4, 5.0), 0.4, 10), Color(1.0, 1.0, 1.0, 0.8))


static func _draw_glimmer(canvas: CanvasItem) -> void:
	var outline := PackedVector2Array()
	for index: int in 8:
		outline.append(Vector2.from_angle(TAU * index / 8.0) * (19.0 if index % 2 == 0 else 6.5))
	_draw_edge(canvas, outline)
	canvas.draw_colored_polygon(outline, Color("ffd97a"))


static func _draw_ball(canvas: CanvasItem, center: Vector2, radii: Vector2, light: Color, dark: Color) -> void:
	var outline: PackedVector2Array = OrganicShape.ellipse(center, radii, 0.0, 24)
	_draw_edge(canvas, outline)
	canvas.draw_polygon(outline, OrganicShape.vertical_gradient(outline, light, dark, center.y - radii.y, center.y + radii.y))
	canvas.draw_colored_polygon(OrganicShape.ellipse(center - radii * Vector2(0.35, 0.45), radii * Vector2(0.3, 0.2), -0.5, 10), Color(1.0, 1.0, 1.0, 0.75))


static func _draw_leaves(canvas: CanvasItem, at: Vector2) -> void:
	for side: float in [-1.0, 1.0]:
		var leaf: PackedVector2Array = OrganicShape.ellipse(at + Vector2(side * 8.0, -1.0), Vector2(9.0, 4.4), side * -0.35, 14)
		_draw_edge(canvas, leaf)
		canvas.draw_colored_polygon(leaf, LEAF if side > 0.0 else LEAF.darkened(0.2))


static func _draw_edge(canvas: CanvasItem, shape: PackedVector2Array) -> void:
	var closed: PackedVector2Array = shape.duplicate()
	closed.append(shape[0])
	canvas.draw_polyline(closed, OUTLINE, 4.6, true)

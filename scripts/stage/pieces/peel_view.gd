class_name PeelView
extends PieceView
## A banana peel, waiting.

const FRUIT := Color("ffdf4a")


func _draw() -> void:
	var peel: PeelModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y - 1.0)
	var batch := PolygonBatch.new()
	if peel.time < 0.0:
		batch.add(OrganicShape.ellipse(foot + Vector2(0.0, 1.0), Vector2(27.0, 4.0)), Color(0.02, 0.02, 0.08, 0.35))
		batch.transform = Transform2D(0.0, foot)
	else:
		# It flies off the other way and spins.
		if peel.time > 1.2:
			return
		var way := Vector2(-peel.side * 260.0 * peel.time, -560.0 * peel.time + 900.0 * peel.time * peel.time)
		batch.transform = Transform2D(-peel.side * peel.time * 17.0, foot + way)
	for pass_index: int in 2:
		var color: Color = FoodPainter.OUTLINE if pass_index == 0 else FRUIT
		var extra: float = 5.0 if pass_index == 0 else 0.0
		for leaf: Vector4 in [Vector4(-15.0, -22.0, -29.0, -2.0), Vector4(15.0, -22.0, 30.0, -3.0), Vector4(-2.0, -12.0, -5.0, -1.0)]:
			batch.add_shape(OrganicShape.tapered(Vector2(0.0, -17.0), Vector2(leaf.x, leaf.y), Vector2(leaf.z, leaf.w), 11.0 + extra, 5.0 + extra, 8),
					_fill(18, color if leaf.x > -10.0 else color.darkened(0.08)))
		batch.add_shape(OrganicShape.tapered(Vector2(0.0, -12.0), Vector2(1.0, -24.0), Vector2(5.0, -31.0), 13.0 + extra, 5.0 + extra, 6), _fill(14, color))
	batch.add(OrganicShape.ellipse(Vector2(5.5, -32.0), Vector2(4.0, 3.2), 0.0, 10), Color("6b4a2a"))
	for freckle: Vector2 in [Vector2(-13.0, -15.0), Vector2(-19.0, -9.0), Vector2(17.0, -13.0), Vector2(23.0, -8.0), Vector2(1.0, -20.0)]:
		batch.add(OrganicShape.ellipse(freckle, Vector2(1.8, 1.3), 0.4, 8), Color("b07a1e"))
	batch.add_polyline(PackedVector2Array([Vector2(3.0, -20.0), Vector2(12.0, -19.0), Vector2(20.0, -13.0)]), Color(1.0, 1.0, 0.85, 0.7), 2.2)
	batch.draw_on(self)


func _fill(count: int, color: Color) -> PackedColorArray:
	var colors := PackedColorArray()
	colors.resize(count)
	colors.fill(color)
	return colors

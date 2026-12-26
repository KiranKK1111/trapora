class_name PianoView
extends PieceView
## First only a shadow on the ground. Then a grand piano, or a piece of the sky.

const EDGE := FoodPainter.OUTLINE
const WOOD := Color("4a2338")


func _draw() -> void:
	var piano: PianoModel = model
	var batch := PolygonBatch.new()
	var floor_y: float = model.spec.cells.end.y * Playfield.CELL - position.y
	var middle: float = model.rect.size.x * 0.5
	match piano.state:
		PianoModel.State.HUNTING, PianoModel.State.AIMING:
			var share: float = 1.0 if piano.state == PianoModel.State.AIMING else minf(piano.time / (model.spec.period * 0.1), 1.0)
			_add_target(batch, Vector2(middle, floor_y), share, piano.state == PianoModel.State.AIMING)
		PianoModel.State.FALLING:
			_add_target(batch, Vector2(middle, floor_y), 1.0, true)
			for index: int in 4:
				batch.add_line(Vector2(22.0 + index * 27.0, -40.0), Vector2(22.0 + index * 27.0, -170.0 - 40.0 * (index % 2)), Color(1.0, 1.0, 1.0, 0.4), 5.0)
			_add_body(batch, 0.0)
		PianoModel.State.BROKEN:
			_add_wreck(batch, piano.time / PianoModel.BROKEN_TIME)
	batch.draw_on(self)


func _add_target(batch: PolygonBatch, at: Vector2, share: float, is_locked: bool) -> void:
	batch.add(OrganicShape.ellipse(at, Vector2(30.0 + 38.0 * share, 6.0 + 5.0 * share), 0.0, 28), Color(0.03, 0.0, 0.08, 0.3 + 0.35 * share))
	if is_locked and fmod(_time, 0.16) < 0.1:
		batch.add(OrganicShape.ellipse(at, Vector2(68.0, 11.0), 0.0, 28), Color(1.0, 0.25, 0.2, 0.55))


func _add_body(batch: PolygonBatch, tilt: float) -> void:
	var size: Vector2 = model.rect.size
	batch.transform = Transform2D(tilt, Vector2(size.x * 0.5, size.y))
	if model.spec.variant == PianoModel.ROCK:
		_add_rock(batch)
		return
	for x: float in [-46.0, 40.0]:
		batch.add_line(Vector2(x, -32.0), Vector2(x, -2.0), EDGE, 13.0)
		batch.add_line(Vector2(x, -32.0), Vector2(x, -4.0), WOOD, 7.0)
	batch.add(PackedVector2Array([Vector2(-62.0, -28.0), Vector2(-62.0, -60.0), Vector2(-40.0, -90.0), Vector2(56.0, -76.0), Vector2(62.0, -28.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-57.0, -33.0), Vector2(-57.0, -58.0), Vector2(-38.0, -84.0), Vector2(51.0, -71.0), Vector2(57.0, -33.0)]), WOOD)
	batch.add(PackedVector2Array([Vector2(-38.0, -84.0), Vector2(51.0, -71.0), Vector2(51.0, -65.0), Vector2(-38.0, -77.0)]), WOOD.lightened(0.3))
	batch.add(PackedVector2Array([Vector2(-60.0, -36.0), Vector2(-60.0, -50.0), Vector2(60.0, -50.0), Vector2(60.0, -36.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-56.0, -38.0), Vector2(-56.0, -48.0), Vector2(56.0, -48.0), Vector2(56.0, -38.0)]), Color("fffbea"))
	for index: int in 13:
		var x: float = -52.0 + index * 8.6
		batch.add_line(Vector2(x, -48.0), Vector2(x, -38.0), Color("b8b0c0"), 1.2)
		if index % 7 != 2 and index % 7 != 6:
			batch.add_line(Vector2(x, -48.0), Vector2(x, -42.0), EDGE, 4.4)


func _add_rock(batch: PolygonBatch) -> void:
	var outline := PackedVector2Array([Vector2(-58.0, -26.0), Vector2(-48.0, -68.0), Vector2(-14.0, -91.0), Vector2(32.0, -84.0), Vector2(60.0, -46.0), Vector2(46.0, -8.0), Vector2(4.0, 0.0), Vector2(-40.0, -5.0)])
	batch.add(outline, EDGE)
	var stone := Transform2D(0.0, Vector2(0.92, 0.92), 0.0, Vector2(0.0, -4.0)) * outline
	batch.add(stone, Color("6a3238"))
	batch.add(PackedVector2Array([Vector2(-44.0, -64.0), Vector2(-13.0, -86.0), Vector2(28.0, -79.0), Vector2(-4.0, -58.0)]), Color("a0504a"))
	for crack: PackedVector2Array in [PackedVector2Array([Vector2(-40.0, -30.0), Vector2(-14.0, -42.0), Vector2(2.0, -22.0), Vector2(30.0, -34.0)]), PackedVector2Array([Vector2(8.0, -66.0), Vector2(20.0, -50.0), Vector2(40.0, -56.0)])]:
		batch.add_polyline(crack, Color("ff7a2a"), 7.0)
		batch.add_polyline(crack, Color("ffe07a"), 3.0)


func _add_wreck(batch: PolygonBatch, share: float) -> void:
	var fade: float = 1.0 - share * share
	var size: Vector2 = model.rect.size
	for index: int in 11:
		var way := Vector2((index - 5) * 34.0, -190.0 - 40.0 * (index * 7 % 4))
		var at := Vector2(size.x * 0.5, size.y - 26.0) + way * share * 1.2 + Vector2(0.0, 420.0 * share * share)
		at.y = minf(at.y, size.y - 5.0)
		batch.transform = Transform2D(share * (index - 5) * 1.7, at)
		var is_rock: bool = model.spec.variant == PianoModel.ROCK
		var color: Color = (Color("a0504a") if index % 2 == 0 else Color("6a3238")) if is_rock else (Color("fffbea") if index % 3 == 0 else WOOD.lightened(0.15))
		batch.add(PackedVector2Array([Vector2(-17.0, -8.0), Vector2(17.0, -7.0), Vector2(15.0, 8.0), Vector2(-15.0, 7.0)]), Color(EDGE, fade))
		batch.add(PackedVector2Array([Vector2(-14.0, -5.0), Vector2(14.0, -4.0), Vector2(12.0, 5.0), Vector2(-12.0, 4.0)]), Color(color, fade))
	if model.spec.variant == PianoModel.ROCK:
		return
	# The last notes leave the instrument.
	for index: int in 3:
		batch.transform = Transform2D(sin(_time * 4.0 + index) * 0.3, Vector2(size.x * (0.2 + 0.3 * index), size.y - 90.0 - 130.0 * share - 20.0 * index))
		batch.add(OrganicShape.ellipse(Vector2(-5.0, 0.0), Vector2(8.0, 6.0), -0.4, 14), Color(EDGE, fade))
		batch.add_line(Vector2(1.5, -1.0), Vector2(1.5, -29.0), Color(EDGE, fade), 3.2)
		batch.add_line(Vector2(1.5, -28.0), Vector2(13.0, -20.0), Color(EDGE, fade), 4.4)

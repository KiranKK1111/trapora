class_name PianoView
extends PieceView
## First only a shadow on the ground. Then a grand piano, or a piece of the sky.

const WOOD := Color("3a1a12")
const IVORY := Color("efe8d6")
const INK := Color("1c1210")
const PIANO_UNIT: float = 43.0
const ROCK_UNIT: float = 46.0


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
			batch.draw_on(self)
			batch = PolygonBatch.new()
			_draw_body()
		PianoModel.State.BROKEN:
			_add_wreck(batch, piano.time / PianoModel.BROKEN_TIME)
	batch.draw_on(self)


func _add_target(batch: PolygonBatch, at: Vector2, share: float, is_locked: bool) -> void:
	batch.add(OrganicShape.ellipse(at, Vector2(30.0 + 38.0 * share, 6.0 + 5.0 * share), 0.0, 28), Color(0.03, 0.0, 0.08, 0.3 + 0.35 * share))
	if is_locked and fmod(_time, 0.16) < 0.1:
		batch.add(OrganicShape.ellipse(at, Vector2(68.0, 11.0), 0.0, 28), Color(1.0, 0.25, 0.2, 0.55))


func _draw_body() -> void:
	var size: Vector2 = model.rect.size
	if model.spec.variant != PianoModel.ROCK:
		Sculpture.draw(self, &"piano", 0, Transform2D(0.02 * sin(_time * 20.0), Vector2(size.x * 0.5, size.y)), PIANO_UNIT)
		return
	for index: int in 6:
		var width: float = 130.0 - index * 16.0
		var at := Vector2(size.x * 0.5 + 6.0 * sin(_time * 30.0 + index * 2.0), 20.0 - index * 38.0)
		draw_texture_rect(Sculpture.SOFT, Rect2(at - Vector2.ONE * width * 0.5, Vector2.ONE * width), false, Color(1.0, 0.75 - 0.1 * index, 0.25, 0.6 - 0.09 * index))
	Sculpture.draw(self, &"meteor", 0, Transform2D(0.06 * sin(_time * 9.0), size * 0.5), ROCK_UNIT)


func _add_wreck(batch: PolygonBatch, share: float) -> void:
	var fade: float = 1.0 - share * share
	var size: Vector2 = model.rect.size
	for index: int in 11:
		var way := Vector2((index - 5) * 34.0, -190.0 - 40.0 * (index * 7 % 4))
		var at := Vector2(size.x * 0.5, size.y - 26.0) + way * share * 1.2 + Vector2(0.0, 420.0 * share * share)
		at.y = minf(at.y, size.y - 5.0)
		batch.transform = Transform2D(share * (index - 5) * 1.7, at)
		if model.spec.variant == PianoModel.ROCK:
			batch.draw_on(self)
			batch = PolygonBatch.new()
			Sculpture.draw(self, &"boulders", 1 + index % 3, Transform2D(share * (index - 5) * 1.7, at), 17.0 + index % 4 * 3.0, Color(0.42, 0.33, 0.31, fade))
			continue
		var color: Color = IVORY if index % 3 == 0 else WOOD.lightened(0.05 * (index % 4))
		batch.add_shape(PackedVector2Array([Vector2(-17.0, -5.0), Vector2(16.0, -6.0), Vector2(19.0, 3.0), Vector2(-14.0, 6.0)]), PackedColorArray([Color(color.lightened(0.2), fade), Color(color.lightened(0.2), fade), Color(color.darkened(0.4), fade), Color(color.darkened(0.4), fade)]))
	if model.spec.variant == PianoModel.ROCK:
		return
	# The last notes leave the instrument.
	for index: int in 3:
		batch.transform = Transform2D(sin(_time * 4.0 + index) * 0.3, Vector2(size.x * (0.2 + 0.3 * index), size.y - 90.0 - 130.0 * share - 20.0 * index))
		batch.add(OrganicShape.ellipse(Vector2(-5.0, 0.0), Vector2(8.0, 6.0), -0.4, 14), Color(INK, fade))
		batch.add_line(Vector2(1.5, -1.0), Vector2(1.5, -29.0), Color(INK, fade), 3.2)
		batch.add_line(Vector2(1.5, -28.0), Vector2(13.0, -20.0), Color(INK, fade), 4.4)

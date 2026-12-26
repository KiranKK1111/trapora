class_name SneezerView
extends PieceView
## A fluffy round creature with a large red nose, a scarf and a cold.

const FUR := Color("8fc7e8")
const NOSE := Color("ff7a70")
const SCARF := Color("ffd36b")
const STRIPE := Color("ff8a5c")


func _draw() -> void:
	var sneezer: SneezerModel = model
	var side: float = signf(model.spec.travel.x)
	var breath: float = 0.0
	var blast: float = 0.0
	match sneezer.state:
		SneezerModel.State.INHALING:
			breath = smoothstep(0.0, 1.0, sneezer.time / SneezerModel.INHALE_TIME)
		SneezerModel.State.SNEEZING:
			blast = 1.0
		SneezerModel.State.RESTING:
			blast = maxf(0.0, 1.0 - sneezer.time * 3.0)
	var tremble: float = sin(_time * 70.0) * 2.2 * breath
	var idle: float = 0.02 * sin(_time * 3.0)
	var stretch := Vector2(1.0 + 0.2 * breath + 0.22 * blast - idle, 1.0 + 0.24 * breath - 0.26 * blast + idle)
	var foot := Vector2(model.rect.size.x * 0.5 + tremble, model.rect.size.y)
	var lean: float = side * (-0.16 * breath + 0.24 * blast)
	var batch := PolygonBatch.new()
	batch.add(OrganicShape.ellipse(Vector2(foot.x, foot.y + 1.0), Vector2(56.0, 6.0)), Color(0.02, 0.02, 0.08, 0.35))
	batch.transform = Transform2D(lean, stretch * Vector2(side, 1.0), 0.0, foot)
	_add_body(batch, sneezer, breath, blast)
	batch.transform = Transform2D.IDENTITY
	if blast > 0.0:
		_add_blast(batch, foot + Vector2(side * 62.0, -46.0), side, sneezer.is_hiccup(), sneezer.time if sneezer.state == SneezerModel.State.SNEEZING else 0.14 + sneezer.time)
	elif breath > 0.0:
		_add_draught(batch, foot + Vector2(side * 54.0, -48.0), side, breath)
	batch.draw_on(self)


func _add_body(batch: PolygonBatch, sneezer: SneezerModel, breath: float, blast: float) -> void:
	var outline: Color = FoodPainter.OUTLINE
	for x: float in [-22.0, 22.0]:
		batch.add(OrganicShape.ellipse(Vector2(x, -5.0), Vector2(17.0, 9.0)), outline)
		batch.add(OrganicShape.ellipse(Vector2(x, -5.5), Vector2(14.0, 6.5)), FUR.darkened(0.35))
	# Tufts all around make the fur fluffy.
	var middle := Vector2(0.0, -48.0)
	var radii := Vector2(48.0, 44.0)
	for index: int in 17:
		var way := Vector2.from_angle(PI * 0.9 + PI * 1.2 * index / 16.0)
		batch.add(OrganicShape.ellipse(middle + way * radii, Vector2(12.0, 8.0), way.angle(), 12), outline)
	batch.add(OrganicShape.ellipse(middle, radii + Vector2(3.0, 3.0)), outline)
	for index: int in 17:
		var way := Vector2.from_angle(PI * 0.9 + PI * 1.2 * index / 16.0)
		batch.add(OrganicShape.ellipse(middle + way * (radii - Vector2(2.0, 2.0)), Vector2(10.0, 6.0), way.angle(), 12), FUR.lightened(0.05 + 0.12 * maxf(-way.y, 0.0)))
	batch.add(OrganicShape.ellipse(middle, radii), FUR.darkened(0.08))
	batch.add(OrganicShape.ellipse(middle + Vector2(-2.0, -8.0), radii * Vector2(0.88, 0.8)), FUR.lightened(0.1))
	batch.add(OrganicShape.ellipse(middle + Vector2(16.0, 18.0), Vector2(26.0, 19.0)), FUR.lightened(0.42))
	# A striped scarf with a loose end.
	var end := Vector2(-40.0 - 14.0 * blast, 0.0 - 16.0 * blast)
	batch.add_line(Vector2(-27.0, -22.0), end, outline, 17.0)
	batch.add_line(Vector2(-27.0, -22.0), end + Vector2(1.0, -3.0), SCARF.darkened(0.1), 11.0)
	batch.add_line(Vector2(-27.0, -22.0).lerp(end, 0.55), Vector2(-27.0, -22.0).lerp(end, 0.75), STRIPE, 11.0)
	var line := PackedVector2Array()
	for index: int in 13:
		line.append(Vector2(-47.0 + index * 94.0 / 12.0, -32.0 + 13.0 * sin(PI * index / 12.0)))
	batch.add_polyline(line, outline, 16.0)
	for index: int in 12:
		batch.add_line(line[index], line[index + 1], SCARF if index % 3 != 1 else STRIPE, 10.0)
	batch.add(OrganicShape.ellipse(Vector2(-27.0, -22.0), Vector2(9.5, 9.0)), outline)
	batch.add(OrganicShape.ellipse(Vector2(-27.0, -22.0), Vector2(6.5, 6.0)), SCARF)
	_add_face(batch, sneezer, breath, blast)


func _add_face(batch: PolygonBatch, sneezer: SneezerModel, breath: float, blast: float) -> void:
	var outline: Color = FoodPainter.OUTLINE
	var is_shut: bool = blast > 0.3 or breath > 0.75
	for x: float in [6.0, 34.0]:
		var eye := Vector2(x, -66.0)
		if is_shut:
			batch.add_polyline(PackedVector2Array([eye + Vector2(-7.0, -5.0), eye + Vector2(4.0, 0.0), eye + Vector2(-7.0, 5.0)]) if x < 20.0
					else PackedVector2Array([eye + Vector2(7.0, -5.0), eye + Vector2(-4.0, 0.0), eye + Vector2(7.0, 5.0)]), outline, 3.6)
		else:
			batch.add(OrganicShape.ellipse(eye, Vector2(8.5, 9.5)), outline)
			batch.add(OrganicShape.ellipse(eye, Vector2(6.5, 7.5)), Color.WHITE)
			batch.add(OrganicShape.ellipse(eye + Vector2(1.5, 1.0 - 4.0 * breath), Vector2(3.4, 4.2)), outline)
			# Tired lids.
			if sneezer.state == SneezerModel.State.CALM:
				batch.add(PackedVector2Array([eye + Vector2(-9.0, -10.0), eye + Vector2(9.0, -10.0), eye + Vector2(9.0, -1.0), eye + Vector2(-9.0, -1.0)]), FUR.darkened(0.1))
	var nose := Vector2(24.0 + 5.0 * breath, -50.0 - 5.0 * breath)
	var swollen: float = 1.0 + 0.4 * breath + 0.06 * sin(_time * 5.0)
	batch.add(OrganicShape.ellipse(nose, Vector2(17.0, 13.5) * swollen), outline)
	batch.add(OrganicShape.ellipse(nose, Vector2(14.2, 10.8) * swollen), NOSE)
	batch.add(OrganicShape.ellipse(nose + Vector2(-4.0, -4.5), Vector2(5.0, 3.0) * swollen), Color(1.0, 1.0, 1.0, 0.65))
	var mouth := Vector2(26.0, -29.0)
	var open: float = maxf(0.75 * breath, blast)
	batch.add(OrganicShape.ellipse(mouth, Vector2(7.0 + 6.0 * open, 2.5 + 9.0 * open)), outline)
	if open > 0.3:
		batch.add(OrganicShape.ellipse(mouth + Vector2(0.0, 4.0 * open), Vector2(7.0, 4.0) * open), Color("ff8f9d"))


## Air that is drawn in.
func _add_draught(batch: PolygonBatch, at: Vector2, side: float, breath: float) -> void:
	for index: int in 9:
		var share: float = fposmod(-_time * 1.9 + index * 0.31, 1.0)
		var from: Vector2 = at + Vector2(side * share * 190.0, (index - 4.0) * 17.0 * (0.25 + share))
		var way: Vector2 = (from - at).normalized() * 30.0
		batch.add(OrganicShape.tapered(from, from + way * 0.5, from + way, 4.0, 1.0, 4), Color(1.0, 1.0, 1.0, 0.65 * breath * sin(share * PI)))


func _add_blast(batch: PolygonBatch, at: Vector2, side: float, is_upward: bool, age: float) -> void:
	var fade: float = clampf(1.0 - age * 2.2, 0.0, 1.0)
	var way := Vector2(side * 0.35, -1.0).normalized() if is_upward else Vector2(side, -0.22).normalized()
	for index: int in 16:
		var spread: float = (index * 7 % 16 / 15.0 - 0.5) * 1.1
		var distance: float = (90.0 + 60.0 * (index % 4)) * (0.35 + age * 4.0)
		var from: Vector2 = at + way.rotated(spread * 0.5) * distance * 0.35
		var to: Vector2 = at + way.rotated(spread) * distance
		batch.add(OrganicShape.tapered(from, from.lerp(to, 0.5), to, 9.0, 2.0, 5), Color(0.94, 1.0, 1.0, 0.6 * fade))
		batch.add(OrganicShape.ellipse(to, Vector2(5.0, 5.0) * (1.0 + index % 3), 0.0, 10), Color(0.75, 0.95, 1.0, 0.8 * fade))

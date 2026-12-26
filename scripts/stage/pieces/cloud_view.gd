class_name CloudView
extends PieceView
## A small cloud with a very bad temper. A kind one turns pink and makes a rainbow.

const CALM := Color("aab4d4")
const DARK := Color("4b4a72")
const PINK := Color("ffd6ec")
const BOLT := Color("fff59a")
const RAINBOW: Array[Color] = [Color("ff7a8a"), Color("ffb45a"), Color("ffe95a"), Color("7fe89a"), Color("7ab8ff"), Color("c08aff")]
const PUFFS: Array[Vector3] = [Vector3(-42.0, 8.0, 21.0), Vector3(-20.0, -8.0, 27.0), Vector3(12.0, -12.0, 30.0), Vector3(40.0, 4.0, 23.0), Vector3(0.0, 12.0, 25.0)]

var _mood: float = 0.0


func sync(delta: float) -> void:
	var state: CloudModel.State = (model as CloudModel).state
	var is_angry: bool = state == CloudModel.State.WARNING or state == CloudModel.State.STRIKING
	_mood = move_toward(_mood, 1.0 if is_angry else 0.0, delta * 5.0)
	super(delta)


func _draw() -> void:
	var cloud: CloudModel = model
	var middle: Vector2 = model.rect.size * 0.5
	var batch := PolygonBatch.new()
	var is_cheerful: bool = cloud.state == CloudModel.State.CHEERFUL
	if is_cheerful:
		_add_rainbow(batch, middle, minf(cloud.time * 2.5, 1.0))
	elif cloud.state == CloudModel.State.STRIKING:
		_add_bolt(batch, cloud)
	elif cloud.state == CloudModel.State.WARNING:
		_add_warning(batch, cloud)
	elif cloud.state == CloudModel.State.FOLLOWING:
		# Rain falls where it goes.
		for index: int in 6:
			var share: float = fposmod(_time * 1.7 + index * 0.37, 1.0)
			var drop := middle + Vector2((index - 2.5) * 17.0, 30.0 + share * 90.0)
			batch.add_line(drop, drop + Vector2(-2.0, 11.0), Color(0.7, 0.85, 1.0, 0.6 * (1.0 - share)), 2.6)
	var shake: float = sin(_time * 75.0) * 3.0 * _mood
	batch.transform = Transform2D(0.0, middle + Vector2(shake, 4.0 * sin(_time * 2.6)))
	var color: Color = PINK if is_cheerful else CALM.lerp(DARK, _mood)
	for puff: Vector3 in PUFFS:
		batch.add(OrganicShape.ellipse(Vector2(puff.x, puff.y), Vector2(puff.z + 3.5, puff.z + 3.0)), FoodPainter.OUTLINE)
	for puff: Vector3 in PUFFS:
		batch.add(OrganicShape.ellipse(Vector2(puff.x, puff.y), Vector2(puff.z, puff.z)), color)
	for puff: Vector3 in PUFFS:
		batch.add(OrganicShape.ellipse(Vector2(puff.x - 3.0, puff.y - 5.0), Vector2(puff.z, puff.z) * 0.74), color.lightened(0.28))
	_add_face(batch, is_cheerful)
	batch.draw_on(self)


func _add_face(batch: PolygonBatch, is_cheerful: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(side * 16.0, -2.0)
		if is_cheerful:
			batch.add_polyline(PackedVector2Array([eye + Vector2(-7.0, 3.0), eye + Vector2(0.0, -5.0), eye + Vector2(7.0, 3.0)]), FoodPainter.OUTLINE, 3.6)
			batch.add(OrganicShape.ellipse(eye + Vector2(side * 9.0, 11.0), Vector2(6.0, 3.6)), Color("ff9ac0"))
			continue
		batch.add(OrganicShape.ellipse(eye, Vector2(8.5, 9.0)), Color.WHITE)
		batch.add(OrganicShape.ellipse(eye + Vector2(0.0, 3.0), Vector2(4.2, 4.8)), FoodPainter.OUTLINE)
		batch.add_line(eye + Vector2(-side * 11.0, -4.0), eye + Vector2(side * 10.0, -13.0), FoodPainter.OUTLINE, 5.0)
	var mouth := Vector2(0.0, 17.0)
	if is_cheerful:
		batch.add(OrganicShape.ellipse(mouth, Vector2(8.0, 5.5)), FoodPainter.OUTLINE)
		batch.add(OrganicShape.ellipse(mouth + Vector2(0.0, 2.0), Vector2(5.0, 2.6)), Color("ff7d9d"))
	else:
		batch.add_polyline(PackedVector2Array([mouth + Vector2(-9.0, 4.0), mouth + Vector2(0.0, -2.0 - 3.0 * _mood), mouth + Vector2(9.0, 4.0)]), FoodPainter.OUTLINE, 4.0)


## Light on the ground shows where it is about to strike.
func _add_warning(batch: PolygonBatch, cloud: CloudModel) -> void:
	var bolt := Rect2(cloud.get_bolt().position - position, cloud.get_bolt().size)
	var share: float = cloud.time / CloudModel.WARN_TIME
	batch.add(PackedVector2Array([bolt.position, Vector2(bolt.end.x, bolt.position.y), bolt.end, Vector2(bolt.position.x, bolt.end.y)]), Color(BOLT, 0.08 + 0.16 * share))
	batch.add(OrganicShape.ellipse(Vector2(bolt.get_center().x, bolt.end.y), Vector2(20.0 + 26.0 * share, 7.0)), Color(BOLT, 0.35 + 0.45 * share))
	for index: int in 4:
		var at := Vector2(bolt.get_center().x + sin(_time * 40.0 + index * 9.0) * 34.0, bolt.position.y + fposmod(_time * 700.0 + index * 47.0, 120.0))
		batch.add_line(at, at + Vector2(8.0, 9.0), BOLT, 3.0)


func _add_bolt(batch: PolygonBatch, cloud: CloudModel) -> void:
	var bolt := Rect2(cloud.get_bolt().position - position, cloud.get_bolt().size)
	var fade: float = 1.0 - 0.7 * cloud.time / CloudModel.STRIKE_TIME
	var line := PackedVector2Array()
	var count: int = 7
	for index: int in count + 1:
		var side: float = 0.0 if index == 0 or index == count else (16.0 if (index + int(_time * 30.0)) % 2 == 0 else -16.0)
		line.append(Vector2(bolt.get_center().x + side, lerpf(bolt.position.y - 8.0, bolt.end.y, float(index) / count)))
	for stroke: Vector2 in [Vector2(44.0, 0.18), Vector2(26.0, 0.35), Vector2(15.0, 0.95)]:
		batch.add_polyline(line, Color(BOLT, stroke.y * fade), stroke.x)
	batch.add_polyline(line, Color(1.0, 1.0, 1.0, fade), 6.0)
	batch.add(OrganicShape.ellipse(Vector2(bolt.get_center().x, bolt.end.y), Vector2(62.0, 14.0)), Color(BOLT, 0.8 * fade))


func _add_rainbow(batch: PolygonBatch, middle: Vector2, share: float) -> void:
	for band: int in RAINBOW.size():
		var radius: float = 118.0 - band * 8.0
		var arc := PackedVector2Array()
		for index: int in 19:
			arc.append(middle + Vector2(0.0, 24.0) + Vector2.from_angle(PI + PI * share * index / 18.0) * radius)
		batch.add_polyline(arc, Color(RAINBOW[band], 0.85), 8.6)

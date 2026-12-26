class_name BuoyView
extends PieceView
## A cheerful balloon with a board on its back, or a hole full of sand that has time.

const EDGE := FoodPainter.OUTLINE
const COLORS: Array[Color] = [Color("ff6f8f"), Color("ffb03a"), Color("5fc8ff"), Color("8fdc6a"), Color("b98aff")]

var _color: Color
var _wear: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_color = COLORS[posmod(model.spec.cells.position.x, COLORS.size())]


func _draw() -> void:
	var buoy: BuoyModel = model
	var batch := PolygonBatch.new()
	if buoy.is_sand():
		if model.spec.cells.end.y >= Playfield.ROWS:
			_add_sand(batch, buoy)
		else:
			_add_cloud(batch, buoy)
	elif buoy.state == BuoyModel.State.GONE:
		_add_shreds(batch, buoy)
	else:
		_add_balloon(batch, buoy)
	batch.draw_on(self)


func _add_balloon(batch: PolygonBatch, buoy: BuoyModel) -> void:
	var width: float = model.rect.size.x
	var middle := Vector2(width * 0.5, 0.0)
	_wear = clampf(buoy.shift / (absf(model.spec.travel.y) * Playfield.CELL), 0.0, 1.0)
	var swell: float = 1.0 + 0.16 * _wear + (0.02 * sin(_time * 40.0) if _wear > 0.6 else 0.0)
	var radii := Vector2(width * 0.5, 40.0) * swell
	var body: Vector2 = middle + Vector2(0.0, 7.0 + radii.y * 0.92)
	var color: Color = _color.lerp(Color("ff3a3a"), _wear * 0.6)
	# A tail of string with a tag, and a knot.
	var knot: Vector2 = body + Vector2(0.0, radii.y)
	var line := PackedVector2Array()
	for index: int in 9:
		line.append(knot + Vector2(sin(_time * 2.6 + index * 0.7) * index * 1.3, index * 9.0))
	batch.add_polyline(line, EDGE, 3.0)
	batch.add(PackedVector2Array([knot + Vector2(-9.0, 11.0), knot + Vector2(0.0, -5.0), knot + Vector2(9.0, 11.0)]), EDGE)
	batch.add(OrganicShape.ellipse(body, radii + Vector2(4.0, 4.0), 0.0, 36), EDGE)
	batch.add(OrganicShape.ellipse(body, radii, 0.0, 36), color)
	batch.add(OrganicShape.ellipse(body + Vector2(0.0, radii.y * 0.36), radii * Vector2(0.86, 0.56), 0.0, 30), color.darkened(0.13))
	batch.add(OrganicShape.ellipse(body + Vector2(0.0, -4.0), radii * Vector2(0.88, 0.76), 0.0, 32), color)
	batch.add(OrganicShape.ellipse(body + Vector2(-radii.x * 0.5, -radii.y * 0.38), Vector2(15.0, 8.0), -0.5, 16), Color(1.0, 1.0, 1.0, 0.75))
	# It gets nervous the higher it goes.
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = body + Vector2(side * 14.0, -3.0)
		batch.add(OrganicShape.ellipse(eye, Vector2(7.0, 8.0 + 3.0 * _wear), 0.0, 16), Color.WHITE)
		batch.add(OrganicShape.ellipse(eye + Vector2(0.0, 2.0 - 6.0 * _wear), Vector2(3.4, 4.2 - _wear), 0.0, 12), EDGE)
	batch.add(OrganicShape.ellipse(body + Vector2(0.0, 14.0), Vector2(6.0, 2.5 + 6.0 * _wear), 0.0, 14), EDGE)
	batch.add_line(Vector2(2.0, 3.0), Vector2(width - 2.0, 3.0), EDGE, 13.0)
	batch.add_line(Vector2(5.0, 3.0), Vector2(width - 5.0, 3.0), Color("d99b5c"), 8.0)
	batch.add_line(Vector2(5.0, 0.8), Vector2(width - 5.0, 0.8), Color("f2c48a"), 2.6)


func _add_shreds(batch: PolygonBatch, buoy: BuoyModel) -> void:
	if buoy.time > 0.6:
		return
	for index: int in 12:
		var way := Vector2.from_angle(index * 2.399)
		var at := Vector2(model.rect.size.x * 0.5, 40.0) + way * 260.0 * buoy.time + Vector2(0.0, 700.0 * buoy.time * buoy.time)
		var size: float = 13.0 * (1.0 - buoy.time / 0.6)
		batch.add(PackedVector2Array([at + way * size, at + way.rotated(2.2) * size, at + way.rotated(4.1) * size]), _color)


func _add_sand(batch: PolygonBatch, buoy: BuoyModel) -> void:
	var width: float = model.rect.size.x
	var depth: float = Playfield.ROWS * Playfield.CELL - position.y + 200.0
	var top: Color = _theme.body_top.lerp(_theme.cover_highlight, 0.45)
	var surface := PackedVector2Array([Vector2(width, depth), Vector2(0.0, depth)])
	var count: int = roundi(width / 14.0)
	for index: int in count + 1:
		var x: float = width * index / count
		surface.append(Vector2(x, -buoy.shift * 0.12 + 3.0 * sin(_time * 1.5 + x * 0.05) + 3.0))
	batch.add_shape(surface, OrganicShape.vertical_gradient(surface, top, _theme.body_bottom, 0.0, 170.0))
	# Slow rings, as if something below were swallowing.
	for index: int in 4:
		var share: float = fposmod(index * 0.25 - _time * 0.22, 1.0)
		batch.add(OrganicShape.ellipse(Vector2(width * 0.5, 30.0), Vector2(width * 0.46, 20.0) * share, 0.0, 28), Color(_theme.body_bottom, 0.16))
	for index: int in 5:
		var life: float = fposmod(_time * 0.55 + index * 0.23, 1.0)
		var at := Vector2(width * (0.14 + 0.18 * index), 9.0 - 5.0 * life)
		batch.add(OrganicShape.ellipse(at, Vector2(8.0, 6.0) * life, 0.0, 14), Color(top.lightened(0.3), 0.9 * (1.0 - life * life)))


## High above the ground there is no sand, only a cloud that cannot carry much.
func _add_cloud(batch: PolygonBatch, buoy: BuoyModel) -> void:
	var width: float = model.rect.size.x
	var press: float = clampf(buoy.shift / 60.0, 0.0, 1.0)
	var puffs: int = roundi(width / 34.0)
	for layer: Vector3 in [Vector3(4.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(-8.0, -5.0, 2.0)]:
		var color: Color = [EDGE, Color("c9d6f2"), Color.WHITE][int(layer.z)]
		for index: int in puffs:
			var share: float = (index + 0.5) / puffs
			var radius: float = 24.0 + 7.0 * (index * 3 % 2) + 2.0 * sin(_time * 1.8 + index) + layer.x
			batch.add(OrganicShape.ellipse(Vector2(width * share, 25.0 + layer.y), Vector2(radius * (1.0 + 0.12 * press), radius * (1.0 - 0.2 * press)), 0.0, 22), color)
	batch.add(OrganicShape.ellipse(Vector2(width * 0.5, 34.0), Vector2(width * 0.4, 10.0), 0.0, 22), Color("dfe8fb"))

class_name BuoyView
extends PieceView
## A balloon with a board on its back, or a hole full of sand that has time.

const STRING := Color("c8b48c")
const COLORS: Array[Color] = [Color("e04a5e"), Color("e8952a"), Color("3f9ad8"), Color("5fae4a"), Color("8f62d8")]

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
			_draw_cushion(buoy)
	elif buoy.state == BuoyModel.State.GONE:
		_add_shreds(batch, buoy)
	else:
		_draw_balloon(buoy)
	batch.draw_on(self)


func _draw_balloon(buoy: BuoyModel) -> void:
	var width: float = model.rect.size.x
	_wear = clampf(buoy.shift / (absf(model.spec.travel.y) * Playfield.CELL), 0.0, 1.0)
	var swell: float = 1.0 + 0.16 * _wear + (0.02 * sin(_time * 40.0) if _wear > 0.6 else 0.0)
	var radii := Vector2(width * 0.5, 42.0) * swell
	var body := Vector2(width * 0.5, 7.0 + radii.y * 0.92)
	var knot: Vector2 = body + Vector2(0.0, radii.y * 1.1)
	var line := PackedVector2Array()
	for index: int in 9:
		line.append(knot + Vector2(sin(_time * 2.6 + index * 0.7) * index * 1.3, index * 9.0))
	draw_polyline(line, STRING, 2.0, true)
	# Stretched rubber gets thin: it turns red, lets light through and swells.
	Sculpture.draw(self, &"balloon", 0, Transform2D(0.02 * sin(_time * 2.0), radii / 0.92, 0.0, body), 1.0, _color.lerp(Color("ff3a30"), _wear * 0.7).lightened(0.1 + 0.15 * _wear))
	Sculpture.draw(self, &"bench", 0, Transform2D(0.0, Vector2(width / 2.36, 36.0), 0.0, Vector2(width * 0.5, 3.0)), 1.0)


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
func _draw_cushion(buoy: BuoyModel) -> void:
	var width: float = model.rect.size.x
	var press: float = clampf(buoy.shift / 60.0, 0.0, 1.0)
	_draw_puffs(Vector2(width * 0.5, 26.0 + 2.0 * sin(_time * 1.8)), Vector2(width * 0.66 * (1.0 + 0.08 * press), 34.0 * (1.0 - 0.25 * press)),
			Color("a9b6d2").lerp(_theme.light, 0.3), Color.WHITE, 0.9)

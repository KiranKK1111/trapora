class_name BeltView
extends PieceView
## A rubber conveyor belt on steel rollers, with painted arrows, or a sheet of polished ice.

const RUBBER := Color("2c2a2c")
const STEEL := Color("8e9094")
const DARK := Color("0d0c10")
const ICE := Color("bfeaff")
const ARROW_SPACING: float = 62.0

var _shift: float = 0.0


func sync(delta: float) -> void:
	_shift += (model as BeltModel).pace * delta
	super(delta)


func _draw() -> void:
	var size: Vector2 = model.rect.size
	var batch := PolygonBatch.new()
	if model.spec.variant == BeltModel.ICE:
		_add_ice(batch, size)
		batch.draw_on(self)
		return
	var pace: float = (model as BeltModel).pace
	var frame: PackedVector2Array = _box(Rect2(0.0, 6.0, size.x, 38.0))
	batch.add_shape(frame, OrganicShape.vertical_gradient(frame, DARK, Color("1f1d22"), 6.0, 44.0))
	var count: int = roundi(size.x / 44.0)
	for index: int in count:
		_add_roller(batch, Vector2((index + 0.5) * size.x / count, 25.0))
	# The belt runs over the rollers and back below them.
	for area: Rect2 in [Rect2(0.0, 0.0, size.x, 10.0), Rect2(0.0, 40.0, size.x, 6.0)]:
		var band: PackedVector2Array = _box(area)
		batch.add_shape(band, OrganicShape.vertical_gradient(band, RUBBER.lightened(0.3), RUBBER.darkened(0.45), area.position.y, area.end.y))
	for index: int in int(size.x / 20.0) + 1:
		var x: float = fposmod(index * 20.0 + _shift, size.x)
		batch.add_line(Vector2(x, 0.5), Vector2(x, 9.0), Color(DARK, 0.75), 2.6)
		batch.add_line(Vector2(minf(x + 2.0, size.x), 0.5), Vector2(minf(x + 2.0, size.x), 6.0), Color(1.0, 1.0, 1.0, 0.16), 1.4)
	var way: float = signf(pace)
	for index: int in int(size.x / ARROW_SPACING):
		var x: float = fposmod(index * ARROW_SPACING + _shift, int(size.x / ARROW_SPACING) * ARROW_SPACING) + 22.0
		if x > size.x - 14.0:
			continue
		var tip := Vector2(x + way * 9.0, 25.0)
		var arrow := PackedVector2Array([tip + Vector2(-way * 11.0, -9.0), tip, tip + Vector2(-way * 11.0, 9.0)])
		batch.add_polyline(Transform2D(0.0, Vector2(0.0, 2.0)) * arrow, Color(DARK, 0.7), 6.0)
		batch.add_polyline(arrow, _theme.accent.lerp(Color.WHITE, 0.1), 4.6)
	batch.add(_box(Rect2(0.0, 44.0, size.x, size.y - 44.0)), _theme.body_top.darkened(0.2))
	batch.draw_on(self)


## A steel drum seen from its end, with bolts that show how it turns.
func _add_roller(batch: PolygonBatch, at: Vector2) -> void:
	for ring: int in 4:
		var radius: float = 14.0 - ring * 2.4
		batch.add(OrganicShape.ellipse(at + Vector2(0.4, -0.8) * ring, Vector2.ONE * radius, 0.0, 20), STEEL.darkened(0.62 - ring * 0.17))
	for bolt: int in 3:
		batch.add(OrganicShape.ellipse(at + Vector2.from_angle(_shift / 14.0 + TAU * bolt / 3.0) * 7.0, Vector2.ONE * 1.7, 0.0, 8), DARK)
	batch.add(OrganicShape.ellipse(at, Vector2.ONE * 2.6, 0.0, 10), DARK)


func _add_ice(batch: PolygonBatch, size: Vector2) -> void:
	var body: PackedVector2Array = _box(Rect2(0.0, 0.0, size.x, size.y))
	batch.add_shape(body, OrganicShape.vertical_gradient(body, ICE, ICE.darkened(0.42), 0.0, size.y))
	batch.add(_box(Rect2(0.0, 0.0, size.x, 6.0)), Color.WHITE)
	for index: int in int(size.x / 70.0) + 1:
		var x: float = 18.0 + index * 70.0 + 13.0 * (index * 5 % 3)
		if x + 34.0 < size.x:
			batch.add(PackedVector2Array([Vector2(x, 6.0), Vector2(x + 16.0, 6.0), Vector2(x - 6.0, 46.0), Vector2(x - 14.0, 46.0)]), Color(1.0, 1.0, 1.0, 0.4))
			batch.add(PackedVector2Array([Vector2(x + 24.0, 6.0), Vector2(x + 30.0, 6.0), Vector2(x + 12.0, 38.0), Vector2(x + 9.0, 38.0)]), Color(1.0, 1.0, 1.0, 0.3))
	# A gleam wanders over it, so that nobody can say they had not seen it.
	var gleam: float = fposmod(_time * 170.0, size.x + 500.0) - 60.0
	if gleam > 12.0 and gleam < size.x - 12.0:
		batch.add(SwapperView.create_star(Vector2(gleam, 5.0), 13.0, _time * 2.0), Color.WHITE)


func _box(area: Rect2) -> PackedVector2Array:
	return PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])

class_name BeltView
extends PieceView
## A conveyor belt with rollers and arrows, or a sheet of polished ice.

const RUBBER := Color("3a3550")
const EDGE := FoodPainter.OUTLINE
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
	batch.add(_box(Rect2(-3.0, -2.0, size.x + 6.0, 50.0)), EDGE)
	batch.add(_box(Rect2(0.0, 0.0, size.x, 44.0)), RUBBER)
	batch.add(_box(Rect2(0.0, 0.0, size.x, 7.0)), RUBBER.lightened(0.34))
	batch.add(_box(Rect2(4.0, 13.0, size.x - 8.0, 27.0)), Color("191528"))
	var count: int = roundi(size.x / 44.0)
	for index: int in count:
		var at := Vector2((index + 0.5) * size.x / count, 26.5)
		batch.add(OrganicShape.ellipse(at, Vector2(12.0, 12.0), 0.0, 18), _theme.stone.darkened(0.15))
		batch.add(OrganicShape.ellipse(at, Vector2(9.0, 9.0), 0.0, 16), _theme.stone.lightened(0.25))
		var spoke: Vector2 = Vector2.from_angle(_shift / 12.0) * 8.0
		batch.add_line(at - spoke, at + spoke, EDGE, 3.0)
	# Teeth and arrows run along with the surface.
	for index: int in int(size.x / 20.0) + 1:
		var x: float = fposmod(index * 20.0 + _shift, size.x)
		batch.add_line(Vector2(x, 0.5), Vector2(x, 6.5), EDGE, 3.0)
	var way: float = signf(pace)
	for index: int in int(size.x / ARROW_SPACING):
		var x: float = fposmod(index * ARROW_SPACING + _shift, int(size.x / ARROW_SPACING) * ARROW_SPACING) + 22.0
		if x > size.x - 14.0:
			continue
		var tip := Vector2(x + way * 10.0, 26.5)
		batch.add_polyline(PackedVector2Array([tip + Vector2(-way * 13.0, -11.0), tip, tip + Vector2(-way * 13.0, 11.0)]), Color(_theme.accent, 0.95), 5.5)
	batch.add(_box(Rect2(0.0, 44.0, size.x, size.y - 44.0)), _theme.body_top.darkened(0.2))
	batch.draw_on(self)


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

class_name CakeView
extends PieceView
## A cake with three layers and one candle that burns suspiciously fast.

const EDGE := FoodPainter.OUTLINE
const CREAM := Color("fff4e2")
const PINK := Color("ff8fb4")
const DOUGH := Color("d9935a")
const SPRINKLES: Array[Color] = [Color("fff27a"), Color("8fe0ff"), Color("b8ff9a"), Color.WHITE]
const FIRE: Array[Color] = [Color("ff5a2a"), Color("ffae3a"), Color("fff6c0")]

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(Vector2(model.rect.size.x * 0.5, -28.0), 240.0, Color("ffb84a"), 0.6)
	add_child(_glow)


func _draw() -> void:
	var cake: CakeModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var batch := PolygonBatch.new()
	var fuse: float = clampf(cake.time / (model.spec.period * 0.1), 0.0, 1.0) if cake.state == CakeModel.State.BURNING else 0.0
	_glow.visible = cake.state == CakeModel.State.BURNING
	if cake.state == CakeModel.State.BURSTING or cake.state == CakeModel.State.GONE:
		_add_burst(batch, foot - Vector2(0.0, 30.0), cake.time + (CakeModel.BURST_TIME if cake.state == CakeModel.State.GONE else 0.0), cake.is_party())
		batch.draw_on(self)
		return
	var shake: float = fuse * fuse
	batch.transform = Transform2D(sin(_time * 60.0) * 0.06 * shake, Vector2(1.0 + 0.12 * shake * absf(sin(_time * 22.0)), 1.0 + 0.1 * shake * absf(cos(_time * 22.0))), 0.0, foot)
	if fuse > 0.0 and not cake.is_party():
		# A ring on the ground shows how far to stay away.
		batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2(CakeModel.RADIUS, 13.0), 0.0, 32), Color(1.0, 0.35, 0.2, 0.12 + 0.24 * absf(sin(_time * (6.0 + 16.0 * fuse)))))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -2.0), Vector2(39.0, 6.0), 0.0, 24), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -4.0), Vector2(35.0, 4.5), 0.0, 24), Color("e8ecff"))
	_add_layer(batch, 30.0, -5.0, 23.0, DOUGH)
	_add_layer(batch, 22.0, -27.0, 18.0, PINK)
	batch.add_line(Vector2(0.0, -46.0), Vector2(0.0, -66.0 + 12.0 * fuse), EDGE, 11.0)
	batch.add_line(Vector2(0.0, -46.0), Vector2(0.0, -64.0 + 12.0 * fuse), Color("8fe0ff"), 6.5)
	if cake.state == CakeModel.State.BURNING:
		var tip := Vector2(0.0, -70.0 + 12.0 * fuse)
		var size: float = 1.0 + 0.25 * sin(_time * 31.0) + fuse * 0.6
		batch.add(OrganicShape.ellipse(tip + Vector2(0.0, -5.0 * size), Vector2(7.0, 12.0) * size, 0.0, 16), Color("ff8a2a"))
		batch.add(OrganicShape.ellipse(tip + Vector2(0.0, -3.0 * size), Vector2(3.8, 7.0) * size, 0.0, 14), Color("fff3a0"))
	batch.draw_on(self)


func _add_layer(batch: PolygonBatch, half: float, bottom: float, height: float, color: Color) -> void:
	batch.add(PackedVector2Array([Vector2(-half - 3.0, bottom + 3.0), Vector2(-half - 3.0, bottom - height - 3.0), Vector2(half + 3.0, bottom - height - 3.0), Vector2(half + 3.0, bottom + 3.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-half, bottom), Vector2(-half, bottom - height), Vector2(half, bottom - height), Vector2(half, bottom)]), color)
	batch.add(PackedVector2Array([Vector2(half * 0.5, bottom), Vector2(half * 0.5, bottom - height), Vector2(half, bottom - height), Vector2(half, bottom)]), color.darkened(0.14))
	var drops: int = 6
	for index: int in drops:
		var x: float = lerpf(-half + half / drops, half - half / drops, index / (drops - 1.0))
		batch.add(OrganicShape.ellipse(Vector2(x, bottom - height + 4.0), Vector2(half / drops + 1.6, 6.0 + 3.0 * (index % 2)), 0.0, 12), CREAM)
	batch.add_line(Vector2(-half, bottom - height + 1.0), Vector2(half, bottom - height + 1.0), CREAM, 5.0)
	for index: int in 4:
		batch.add(OrganicShape.ellipse(Vector2((index - 1.5) * half * 0.5, bottom - height * 0.34), Vector2(2.5, 2.5), 0.0, 8), SPRINKLES[index])


func _add_burst(batch: PolygonBatch, center: Vector2, time: float, is_party: bool) -> void:
	if time > 1.3:
		return
	if not is_party and time < 0.42:
		var share: float = minf(time / 0.14, 1.0)
		var fade: float = 1.0 - clampf((time - 0.14) / 0.28, 0.0, 1.0)
		for ring: Vector3 in [Vector3(1.0, 0.0, 0.85), Vector3(0.78, 1.0, 0.95), Vector3(0.5, 2.0, 1.0)]:
			for index: int in 11:
				var at: Vector2 = center + Vector2.from_angle(TAU * index / 11.0 + ring.y) * CakeModel.RADIUS * 0.66 * share * ring.x
				batch.add(OrganicShape.ellipse(at, Vector2.ONE * CakeModel.RADIUS * 0.34 * share * ring.x, 0.0, 18), Color(FIRE[int(ring.y)], fade * ring.z))
	for index: int in 26:
		var way := Vector2.from_angle(index * 2.399 - PI * 0.5) * (120.0 + index * 23 % 190)
		var at: Vector2 = center + way * minf(time * 2.2, 1.0 + time * 0.4) + Vector2(sin(_time * 5.0 + index) * 9.0, 430.0 * time * time - 90.0 * time)
		var color := Color.from_hsv(fposmod(index * 0.137, 1.0), 0.6, 1.0, 1.0 - time / 1.3) if is_party else Color(CREAM if index % 2 == 0 else PINK, 1.0 - time / 1.3)
		batch.add(OrganicShape.ellipse(at, Vector2(7.0, 4.0), time * 9.0 + index, 8), color)

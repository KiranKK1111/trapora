class_name CakeView
extends PieceView
## A cake with three layers and one candle that burns suspiciously fast.

const UNIT: float = 34.0
const CREAM := Color("f6ecdc")
const DOUGH := Color("7a4a2a")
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
	var place: Transform2D = batch.transform
	batch.draw_on(self)
	Sculpture.draw_shadow(self, foot, 42.0)
	Sculpture.draw(self, &"candle", 0, place * Transform2D(0.0, Vector2(24.0, 11.0), 0.0, Vector2(0.0, -56.0 + 12.0 * fuse)), 1.0)
	Sculpture.draw(self, &"cake", 0, place * Transform2D(0.0, Vector2(0.0, -4.0)), UNIT)
	if cake.state != CakeModel.State.BURNING:
		return
	# A flame: soft light around a slim hot middle.
	var tip: Vector2 = place * Vector2(0.0, -70.0 + 12.0 * fuse)
	var size: float = 1.0 + 0.18 * sin(_time * 31.0) + fuse * 0.6
	for step: int in 9:
		var up: float = step / 8.0
		var at: Vector2 = tip + Vector2(3.0 * sin(_time * 23.0 - up * 2.0) * up * up, 1.0 - up * 24.0 * size)
		var wide: float = 9.0 * size * sin(PI * (0.3 + 0.66 * up))
		_draw_soft(at, Vector2(wide, wide * 1.5), Color(FIRE[1].lerp(FIRE[0], up), 0.75))
	for step: int in 5:
		var up: float = step / 4.0
		_draw_soft(tip + Vector2(sin(_time * 23.0) * up * up, -1.0 - up * 11.0 * size), Vector2(5.0, 8.0) * size * (1.0 - 0.6 * up), FIRE[2])


func _add_burst(batch: PolygonBatch, center: Vector2, time: float, is_party: bool) -> void:
	if time > 1.3:
		return
	if not is_party and time < 0.9:
		_draw_fire(center, time)
	for index: int in 26:
		var way := Vector2.from_angle(index * 2.399 - PI * 0.5) * (120.0 + index * 23 % 190)
		var at: Vector2 = center + way * minf(time * 2.2, 1.0 + time * 0.4) + Vector2(sin(_time * 5.0 + index) * 9.0, 430.0 * time * time - 90.0 * time)
		var color := Color.from_hsv(fposmod(index * 0.137, 1.0), 0.6, 1.0, 1.0 - time / 1.3) if is_party else Color(CREAM if index % 2 == 0 else DOUGH, 1.0 - time / 1.3)
		batch.add(OrganicShape.ellipse(at, Vector2(7.0, 4.0), time * 9.0 + index, 8), color)


## Hot in the middle and at the beginning, smoke at the end.
func _draw_fire(center: Vector2, time: float) -> void:
	var grown: float = 1.0 - pow(1.0 - minf(time / 0.2, 1.0), 3.0)
	_draw_soft(center, Vector2.ONE * CakeModel.RADIUS * 2.0 * grown, Color(1.0, 0.75, 0.35, 0.9 * (1.0 - smoothstep(0.05, 0.4, time))))
	for index: int in 34:
		var far: float = sqrt((index + 0.5) / 34.0)
		var at: Vector2 = center + Vector2.from_angle(index * 2.4) * CakeModel.RADIUS * 0.85 * far * grown - Vector2(0.0, 90.0 * time * time)
		var age: float = clampf(time * 2.0 + far * 0.35 - 0.12 * sin(index * 4.0), 0.0, 1.0)
		var tint: Color = Color("fff3c0").lerp(Color("ff9a2a"), smoothstep(0.1, 0.4, age)).lerp(Color("5a2a1c"), smoothstep(0.4, 0.75, age))
		_draw_soft(at, Vector2.ONE * CakeModel.RADIUS * (0.34 + 0.2 * sin(index * 7.0)) * (0.7 + time), Color(tint, 0.9 * (1.0 - smoothstep(0.45, 0.9, time))))

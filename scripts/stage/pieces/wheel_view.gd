class_name WheelView
extends PieceView
## A spiked iron wheel with a face that gets angrier as it grows.

const SPIKES: int = 14
const IRON := Color("5a5f78")
const EDGE := Color("171526")
const EYE := Color("fff3c8")

var _angle: float = 0.0
var _last_x: float = 0.0


func sync(delta: float) -> void:
	var x: float = model.rect.get_center().x
	_angle += (x - _last_x) / maxf(model.rect.size.x * 0.5, 1.0)
	_last_x = x
	super(delta)


func _draw() -> void:
	var wheel: WheelModel = model
	if wheel.state == WheelModel.State.WAITING or wheel.state == WheelModel.State.BROKEN:
		return
	var radius: float = model.rect.size.x * 0.5
	var batch := PolygonBatch.new()
	draw_wheel(batch, Vector2(radius, radius), radius, _angle, _theme.thorn_tip, clampf((radius - 28.0) / 80.0, 0.0, 1.0), 1.0 if wheel.is_chasing() else -1.0, _time)
	batch.draw_on(self)


## Also used for the enormous wheel behind the rift. [param anger] goes from 0 to 1.
static func draw_wheel(batch: PolygonBatch, center: Vector2, radius: float, angle: float, danger: Color, anger: float, side: float, time: float) -> void:
	batch.transform = Transform2D(angle, center)
	for index: int in SPIKES:
		var way := Vector2.from_angle(TAU * index / SPIKES)
		var across: Vector2 = way.orthogonal() * radius * 0.15
		batch.add(PackedVector2Array([way * radius * 0.78 - across * 1.25, way * radius * 1.05, way * radius * 0.78 + across * 1.25]), EDGE)
		batch.add(PackedVector2Array([way * radius * 0.78 - across * 0.85, way * radius * 0.98, way * radius * 0.78 + across * 0.85]), danger)
		batch.add(PackedVector2Array([way * radius * 0.8 - across * 0.6, way * radius * 0.95, way * radius * 0.8]), danger.lightened(0.45))
	batch.add(_circle(0.86 * radius), EDGE)
	batch.add(_circle(0.81 * radius), IRON)
	batch.add(_circle(0.67 * radius), IRON.darkened(0.42))
	for index: int in 6:
		var way := Vector2.from_angle(TAU * index / 6.0)
		batch.add_line(Vector2.ZERO, way * radius * 0.7, IRON.darkened(0.12), radius * 0.13)
		batch.add(OrganicShape.ellipse(way * radius * 0.74, Vector2.ONE * radius * 0.045, 0.0, 8), IRON.lightened(0.5))
	# The light falls from above, however the wheel turns.
	batch.transform = Transform2D(0.0, center)
	for index: int in 9:
		var from := Vector2.from_angle(lerpf(-2.6, -1.0, index / 9.0)) * radius * 0.765
		var to := Vector2.from_angle(lerpf(-2.6, -1.0, (index + 1) / 9.0)) * radius * 0.765
		batch.add_line(from, to, Color(1.0, 1.0, 1.0, 0.3), radius * 0.05)
	_draw_face(batch, center, radius * 0.52, anger, side, time)
	batch.transform = Transform2D.IDENTITY


static func _draw_face(batch: PolygonBatch, center: Vector2, radius: float, anger: float, side: float, time: float) -> void:
	batch.transform = Transform2D(sin(time * 11.0) * 0.07, center)
	batch.add(_circle(radius * 1.08), EDGE)
	batch.add(_circle(radius), Color("c9a24a").lerp(Color("d6452f"), anger))
	batch.add(OrganicShape.ellipse(Vector2(-0.2, -0.45) * radius, Vector2(0.5, 0.26) * radius, -0.3, 14), Color(1.0, 1.0, 1.0, 0.2))
	for index: int in 2:
		var eye := Vector2(side * 0.16 + (index - 0.5) * 0.78, -0.12) * radius
		var open: float = lerpf(0.3, 0.2, anger)
		batch.add(OrganicShape.ellipse(eye, Vector2(0.25, open + 0.04) * radius, 0.0, 16), EDGE)
		batch.add(OrganicShape.ellipse(eye, Vector2(0.21, open) * radius, 0.0, 16), EYE)
		batch.add(OrganicShape.ellipse(eye + Vector2(side * 0.07, 0.02) * radius, Vector2(0.1, minf(0.14, open)) * radius, 0.0, 12), EDGE)
		# Innocent brows are raised, angry ones meet in the middle.
		var inner: float = 1.0 if index == 0 else -1.0
		var tilt: float = lerpf(-0.06, 0.2, anger)
		batch.add_line(eye + Vector2(-0.26 * inner, -0.36 - tilt) * radius, eye + Vector2(0.24 * inner, -0.36 + tilt) * radius, EDGE, radius * 0.13)
	var mouth := Vector2(side * 0.12, 0.46) * radius
	if anger < 0.25:
		for index: int in 6:
			var from := Vector2.from_angle(lerpf(0.3, PI - 0.3, index / 6.0))
			var to := Vector2.from_angle(lerpf(0.3, PI - 0.3, (index + 1) / 6.0))
			batch.add_line(mouth + (from * Vector2(0.3, 0.2) - Vector2(0.0, 0.1)) * radius, mouth + (to * Vector2(0.3, 0.2) - Vector2(0.0, 0.1)) * radius, EDGE, radius * 0.09)
		return
	batch.add(OrganicShape.ellipse(mouth, Vector2(0.5, 0.24) * radius, 0.0, 18), EDGE)
	for index: int in 5:
		var x: float = (index - 2) * 0.17
		var size: float = 0.13 * (1.0 - absf(index - 2) * 0.18)
		batch.add(PackedVector2Array([mouth + Vector2(x - 0.075, -0.19 + absf(x) * 0.2) * radius, mouth + Vector2(x + 0.075, -0.19 + absf(x) * 0.2) * radius, mouth + Vector2(x, -0.17 + size) * radius]), EYE)
		batch.add(PackedVector2Array([mouth + Vector2(x - 0.075, 0.19 - absf(x) * 0.2) * radius, mouth + Vector2(x + 0.075, 0.19 - absf(x) * 0.2) * radius, mouth + Vector2(x, 0.17 - size) * radius]), EYE)


static func _circle(radius: float) -> PackedVector2Array:
	return OrganicShape.ellipse(Vector2.ZERO, Vector2(radius, radius), 0.0, 32)

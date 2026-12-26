class_name KettleView
extends PieceView
## Old Clank: a copper kettle on two short legs, full of steam and bad manners.

const COPPER := Color("d97a45")
const DARK := Color("8f4030")
const GOLD := RulerPainter.GOLD
const EDGE := RulerPainter.EDGE

var _heat: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1


func sync(delta: float) -> void:
	_heat = move_toward(_heat, 1.0 if (model as KettleModel).state == KettleModel.State.THROWING else 0.0, delta * (0.5 if _heat < 1.0 else 2.0))
	super(delta)


func _draw() -> void:
	var kettle: KettleModel = model
	if kettle.state == KettleModel.State.AWAY:
		return
	var batch := PolygonBatch.new()
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var floor_y: float = Playfield.FLOOR_ROW * Playfield.CELL - position.y
	RulerPainter.add_shadow(batch, foot.x, floor_y, 82.0, maxf(floor_y - model.rect.size.y, 0.0))
	var squash := Vector2.ONE
	var lean: float = 0.0
	match kettle.state:
		KettleModel.State.DROPPING, KettleModel.State.HOPPING:
			squash = Vector2(0.94, 1.08)
			lean = signf(kettle._to - kettle._from) * 0.1 if kettle.state == KettleModel.State.HOPPING else 0.0
		KettleModel.State.AIMING:
			squash += Vector2(0.16, -0.2) * exp(-kettle.time * 8.0) * cos(kettle.time * 22.0)
		KettleModel.State.THROWING:
			lean = -kettle.facing * 0.16 * exp(-kettle.time * 7.0) + sin(_time * 48.0) * 0.012
		KettleModel.State.OPEN:
			lean = sin(_time * 3.6) * 0.05
		KettleModel.State.HURT:
			squash = Vector2(1.28, 0.6).lerp(Vector2.ONE, minf(kettle.time * 1.6, 1.0))
		KettleModel.State.BEATEN:
			var share: float = minf(kettle.time / RulerModel.FAREWELL_TIME, 1.0)
			squash = Vector2.ONE * (1.0 - share * share)
			lean = share * 10.0
			foot.y -= 160.0 * share
	batch.transform = Transform2D(lean, squash, 0.0, foot)
	_add_body(batch, kettle)
	batch.transform = Transform2D.IDENTITY
	if kettle.is_open():
		RulerPainter.add_stars(batch, Vector2(foot.x, -36.0), 72.0, _time)
		RulerPainter.add_arrow(batch, Vector2(foot.x, -88.0 + sin(_time * 8.0) * 9.0))
	if not kettle.is_beaten():
		RulerPainter.add_health(batch, Vector2(foot.x, -136.0 if kettle.is_open() else -54.0), kettle.health)
	for ball: KettleModel.Ball in kettle.balls:
		_add_ball(batch, ball)
	batch.draw_on(self)


func _add_body(batch: PolygonBatch, kettle: KettleModel) -> void:
	var way: float = kettle.facing
	var metal: Color = COPPER.lerp(Color("ff5a30"), _heat * 0.6)
	for side: float in [-1.0, 1.0]:
		batch.add_line(Vector2(side * 34.0, -20.0), Vector2(side * 38.0, -6.0), EDGE, 18.0)
		batch.add(OrganicShape.ellipse(Vector2(side * 42.0 + way * 5.0, -6.0), Vector2(24.0, 10.0), 0.0, 18), EDGE)
		batch.add(OrganicShape.ellipse(Vector2(side * 42.0 + way * 5.0, -7.5), Vector2(20.0, 6.5), 0.0, 18), DARK)
	# Handle behind, spout in front.
	var handle := PackedVector2Array()
	for index: int in 13:
		handle.append(Vector2(-way * 58.0, -58.0) + Vector2.from_angle(PI * 0.5 + way * PI * index / 12.0) * Vector2(34.0, 32.0))
	batch.add_polyline(handle, EDGE, 17.0)
	batch.add_polyline(handle, DARK, 9.0)
	var spout := Vector2(way * 54.0, -48.0)
	batch.add(OrganicShape.tapered(spout, spout + Vector2(way * 26.0, 6.0), spout + Vector2(way * 36.0, -34.0), 42.0, 28.0, 7), EDGE)
	batch.add(OrganicShape.tapered(spout, spout + Vector2(way * 26.0, 6.0), spout + Vector2(way * 35.0, -31.0), 32.0, 19.0, 7), metal)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -58.0), Vector2(74.0, 50.0), 0.0, 36), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -58.0), Vector2(69.0, 45.0), 0.0, 36), metal)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -38.0), Vector2(58.0, 23.0), 0.0, 30), DARK.lerp(Color("ff5a30"), _heat * 0.4))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -62.0), Vector2(66.0, 34.0), 0.0, 32), metal)
	batch.add(OrganicShape.ellipse(Vector2(-way * 32.0, -80.0), Vector2(21.0, 8.0), way * 0.45, 18), Color(1.0, 1.0, 1.0, 0.5))
	for index: int in 5:
		batch.add(OrganicShape.ellipse(Vector2((index - 2) * 26.0, -29.0 + absf(index - 2) * 4.0), Vector2(4.0, 4.0), 0.0, 10), GOLD)
	_add_face(batch, kettle, way)
	# The lid dances on the steam as soon as it gets too hot.
	var lift: float = 6.0 * _heat * absf(sin(_time * 25.0)) + (22.0 + 5.0 * sin(_time * 14.0) if kettle.is_open() else 0.0)
	var lid := Transform2D(0.2 * way if kettle.is_open() else 0.0, Vector2(0.0, -100.0 - lift + (18.0 if kettle.is_open() else 0.0)))
	batch.add(lid * OrganicShape.ellipse(Vector2.ZERO, Vector2(46.0, 13.0), 0.0, 26), EDGE)
	batch.add(lid * OrganicShape.ellipse(Vector2(0.0, -2.0), Vector2(41.0, 9.5), 0.0, 26), DARK.lightened(0.15))
	batch.add(lid * OrganicShape.ellipse(Vector2(0.0, -15.0), Vector2(10.0, 9.0), 0.0, 16), EDGE)
	batch.add(lid * OrganicShape.ellipse(Vector2(0.0, -16.0), Vector2(6.5, 6.0), 0.0, 14), GOLD)
	var steam: int = 9 if kettle.is_open() else int(5.0 * _heat)
	for index: int in steam:
		var life: float = fposmod(_time * 1.1 + index * 0.23, 1.0)
		var at := Vector2(sin(index * 2.7 + _time * 2.0) * 34.0 * life, -108.0 - 120.0 * life)
		batch.add(OrganicShape.ellipse(at, Vector2(17.0, 14.0) * (0.5 + life), 0.0, 16), Color(1.0, 1.0, 1.0, 0.5 * (1.0 - life)))


func _add_face(batch: PolygonBatch, kettle: KettleModel, way: float) -> void:
	for side: float in [-1.0, 1.0]:
		var eye := Vector2(way * 16.0 + side * 21.0, -68.0)
		batch.add(OrganicShape.ellipse(eye, Vector2(18.0, 19.0), 0.0, 22), EDGE)
		batch.add(OrganicShape.ellipse(eye, Vector2(14.5, 15.5), 0.0, 22), Color("fffbe8"))
		if kettle.is_away():
			RulerPainter.add_cross(batch, eye, 8.0)
		elif kettle.is_open():
			batch.add_polyline(PackedVector2Array([eye + Vector2(-9.0, 5.0), eye + Vector2(0.0, -4.0), eye + Vector2(9.0, 5.0)]), EDGE, 4.6)
		else:
			batch.add(OrganicShape.ellipse(eye + Vector2(way * 5.0, 2.0), Vector2(6.0, 7.5), 0.0, 14), EDGE)
			batch.add_line(eye + Vector2(-side * 17.0, -10.0), eye + Vector2(side * 17.0, -21.0), EDGE, 7.0)
	batch.add(OrganicShape.ellipse(Vector2(way * 16.0, -40.0), Vector2(23.0, 7.0 + 6.0 * float(kettle.is_open())), 0.0, 20), EDGE)
	for index: int in 3 if not kettle.is_open() else 0:
		batch.add(PackedVector2Array([Vector2(way * 16.0 + (index - 1) * 13.0 - 6.0, -46.0), Vector2(way * 16.0 + (index - 1) * 13.0 + 6.0, -46.0), Vector2(way * 16.0 + (index - 1) * 13.0, -36.0)]), Color("fffbe8"))


func _add_ball(batch: PolygonBatch, ball: KettleModel.Ball) -> void:
	var at: Vector2 = ball.position - position
	for index: int in 3:
		batch.add(OrganicShape.ellipse(at - Vector2(ball.way * (24.0 + index * 19.0), 6.0 * sin(_time * 9.0 + index)), Vector2.ONE * (13.0 - index * 3.0), 0.0, 14), Color(1.0, 1.0, 1.0, 0.35 - 0.1 * index))
	batch.add(OrganicShape.ellipse(at, Vector2.ONE * (KettleModel.BALL_RADIUS + 3.0), 0.0, 26), EDGE)
	batch.add(OrganicShape.ellipse(at, Vector2.ONE * KettleModel.BALL_RADIUS, 0.0, 26), Color("ff6a2a") if ball.is_bouncing else Color("55507a"))
	batch.add(OrganicShape.ellipse(at + Vector2(-7.0, -8.0), Vector2(8.0, 6.0), -0.6, 14), Color(1.0, 1.0, 1.0, 0.6))
	var spin: Vector2 = Vector2.from_angle(ball.position.x / KettleModel.BALL_RADIUS) * 14.0
	batch.add(OrganicShape.ellipse(at + spin, Vector2(4.0, 4.0), 0.0, 10), EDGE)

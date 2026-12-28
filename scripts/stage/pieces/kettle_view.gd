class_name KettleView
extends PieceView
## Old Clank: a copper kettle on four iron legs, with a fire in its belly.

const UNIT: float = 67.0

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
	batch.draw_on(self)
	_draw_body(kettle, Transform2D(lean, squash, 0.0, foot))
	batch = PolygonBatch.new()
	if kettle.is_open():
		RulerPainter.add_stars(batch, Vector2(foot.x, -36.0), 72.0, _time)
		RulerPainter.add_arrow(batch, Vector2(foot.x, -88.0 + sin(_time * 8.0) * 9.0))
	if not kettle.is_beaten():
		RulerPainter.add_health(batch, Vector2(foot.x, -136.0 if kettle.is_open() else -54.0), kettle.health)
	batch.draw_on(self)
	for ball: KettleModel.Ball in kettle.balls:
		_draw_ball(ball)


func _draw_body(kettle: KettleModel, place: Transform2D) -> void:
	var mirror := Transform2D(0.0, Vector2(kettle.facing, 1.0), 0.0, Vector2.ZERO)
	Sculpture.draw(self, &"kettle", 0, place * mirror, UNIT)
	if _heat > 0.0:
		Sculpture.draw(self, &"kettle", 1, place * mirror, UNIT, Color(1.0, 1.0, 1.0, _heat))
	# The lid dances on the steam as soon as it gets too hot.
	var lift: float = 6.0 * _heat * absf(sin(_time * 25.0)) + (6.0 + 5.0 * sin(_time * 14.0) if kettle.is_open() else 0.0)
	_draw_steam(place, 14 if kettle.is_open() else int(8.0 * _heat))
	Sculpture.draw(self, &"kettle_parts", 0, place * Transform2D(0.2 * kettle.facing if kettle.is_open() else 0.0, Vector2(0.0, -103.0 - lift)), UNIT)


func _draw_steam(place: Transform2D, count: int) -> void:
	for index: int in count:
		var life: float = fposmod(_time * 1.1 + index * 0.23, 1.0)
		var at: Vector2 = place * Vector2(sin(index * 2.7 + _time * 2.0) * 34.0 * life, -108.0 - 130.0 * life)
		var size: float = 40.0 + 90.0 * life
		draw_texture_rect(Sculpture.SOFT, Rect2(at - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1.0, 1.0, 1.0, 0.5 * (1.0 - life)))


func _draw_ball(ball: KettleModel.Ball) -> void:
	var at: Vector2 = ball.position - position
	for index: int in 4:
		var size: float = 52.0 - index * 9.0
		var behind: Vector2 = at - Vector2(ball.way * (20.0 + index * 19.0), 6.0 * sin(_time * 9.0 + index))
		draw_texture_rect(Sculpture.SOFT, Rect2(behind - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1.0, 0.6, 0.35, 0.4 - 0.08 * index) if ball.is_bouncing else Color(0.85, 0.85, 0.9, 0.4 - 0.08 * index))
	Sculpture.draw(self, &"kettle_parts", 2 if ball.is_bouncing else 1, Transform2D(ball.position.x / KettleModel.BALL_RADIUS, at), KettleModel.BALL_RADIUS / 0.86)
	var batch := PolygonBatch.new()
	Sculpture.add_roundness(batch, at, KettleModel.BALL_RADIUS, 0.4 if ball.is_bouncing else 0.8)
	batch.draw_on(self)

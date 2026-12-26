class_name OwlView
extends PieceView
## The Midnight Owl: huge eyes, wide wings, and a beak that is a little too long for the ground.

const FEATHERS := Color("4a3f7a")
const LIGHT := Color("8f83c8")
const FACE := Color("e8dcc8")
const GOLD := RulerPainter.GOLD
const EDGE := RulerPainter.EDGE


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1


func _draw() -> void:
	var owl: OwlModel = model
	if owl.state == OwlModel.State.AWAY:
		return
	var batch := PolygonBatch.new()
	var middle: Vector2 = model.rect.size * 0.5
	var floor_y: float = Playfield.FLOOR_ROW * Playfield.CELL - position.y
	RulerPainter.add_shadow(batch, middle.x, floor_y, 74.0, maxf(floor_y - model.rect.size.y, 0.0))
	var beat: float = sin(_time * 9.0)
	var spread: float = 1.0
	var lean: float = 0.0
	var size := Vector2.ONE
	match owl.state:
		OwlModel.State.AIMING:
			beat = 1.0
			middle += Vector2(sin(_time * 70.0) * 2.5, -18.0 * minf(owl.time / OwlModel.AIM_TIME, 1.0))
			_add_aim(batch, middle.x, floor_y)
		OwlModel.State.DIVING:
			beat = 1.4
			spread = 0.35
			size = Vector2(0.86, 1.2)
		OwlModel.State.STUCK:
			beat = 0.6 * sin(_time * 21.0)
			lean = 0.07 * sin(_time * 21.0)
		OwlModel.State.SWEEPING:
			beat = -0.15
			lean = owl.facing * 0.3
			for index: int in 5:
				var from: Vector2 = middle + Vector2(-owl.facing * (90.0 + index * 21.0), -34.0 + index * 19.0)
				batch.add_line(from, from - Vector2(owl.facing * 90.0, 0.0), Color(1.0, 1.0, 1.0, 0.35), 4.0)
		OwlModel.State.HURT:
			lean = owl.time * TAU
		OwlModel.State.BEATEN:
			var share: float = minf(owl.time / RulerModel.FAREWELL_TIME, 1.0)
			lean = share * 11.0
			size = Vector2.ONE * (1.0 - share * share)
			middle.y -= 190.0 * share
	batch.transform = Transform2D(lean, size, 0.0, middle)
	_add_wings(batch, beat, spread)
	_add_body(batch, owl)
	batch.transform = Transform2D.IDENTITY
	if owl.is_open():
		RulerPainter.add_stars(batch, Vector2(middle.x, -30.0), 66.0, _time)
		RulerPainter.add_arrow(batch, Vector2(middle.x, -80.0 + sin(_time * 8.0) * 9.0))
	if not owl.is_beaten():
		RulerPainter.add_health(batch, Vector2(middle.x, -128.0 if owl.is_open() else -52.0), owl.health)
	batch.draw_on(self)


func _add_aim(batch: PolygonBatch, x: float, floor_y: float) -> void:
	batch.add(PackedVector2Array([Vector2(x - 62.0, 90.0), Vector2(x + 62.0, 90.0), Vector2(x + 62.0, floor_y), Vector2(x - 62.0, floor_y)]), Color(1.0, 0.3, 0.3, 0.1 + 0.08 * sin(_time * 40.0)))
	batch.add(OrganicShape.ellipse(Vector2(x, floor_y), Vector2(66.0, 9.0), 0.0, 24), Color(1.0, 0.3, 0.3, 0.55))


func _add_wings(batch: PolygonBatch, beat: float, spread: float) -> void:
	for side: float in [-1.0, 1.0]:
		var root := Vector2(side * 38.0, -12.0)
		for index: int in 5:
			var angle: float = lerpf(-0.75, 0.75, index / 4.0) - beat * 0.55
			var tip: Vector2 = root + Vector2(side * cos(angle) * spread, sin(angle)) * (108.0 - index * 9.0)
			batch.add(OrganicShape.tapered(root, root.lerp(tip, 0.5) + Vector2(0.0, -9.0), tip, 34.0, 13.0, 6), EDGE)
			batch.add(OrganicShape.tapered(root, root.lerp(tip, 0.5) + Vector2(0.0, -9.0), root.lerp(tip, 0.96), 26.0, 8.0, 6), FEATHERS if index % 2 == 0 else FEATHERS.lightened(0.14))


func _add_body(batch: PolygonBatch, owl: OwlModel) -> void:
	batch.add(OrganicShape.ellipse(Vector2(0.0, 6.0), Vector2(59.0, 52.0), 0.0, 32), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, 6.0), Vector2(54.0, 47.0), 0.0, 32), FEATHERS)
	batch.add(OrganicShape.ellipse(Vector2(0.0, 22.0), Vector2(36.0, 28.0), 0.0, 26), LIGHT)
	for index: int in 9:
		var at := Vector2((index % 3 - 1) * 20.0 + (floori(index / 3.0) % 2) * 6.0, 10.0 + floori(index / 3.0) * 12.0)
		batch.add_polyline(PackedVector2Array([at + Vector2(-7.0, -3.0), at + Vector2(0.0, 3.0), at + Vector2(7.0, -3.0)]), FEATHERS.lightened(0.1), 3.4)
	for side: float in [-1.0, 1.0]:
		var ear := Vector2(side * 34.0, -36.0)
		batch.add(PackedVector2Array([ear + Vector2(-side * 20.0, 5.0), ear + Vector2(side * 14.0, -32.0), ear + Vector2(side * 13.0, 14.0)]), EDGE)
		batch.add(PackedVector2Array([ear + Vector2(-side * 14.0, 4.0), ear + Vector2(side * 10.5, -24.0), ear + Vector2(side * 9.0, 11.0)]), LIGHT)
		var eye := Vector2(side * 23.0, -13.0)
		batch.add(OrganicShape.ellipse(eye, Vector2(26.0, 26.0), 0.0, 26), EDGE)
		batch.add(OrganicShape.ellipse(eye, Vector2(23.0, 23.0), 0.0, 26), FACE)
		if owl.is_away():
			RulerPainter.add_cross(batch, eye, 11.0)
			continue
		batch.add(OrganicShape.ellipse(eye, Vector2(17.5, 17.5), 0.0, 24), Color("ff5a4a") if owl.state == OwlModel.State.AIMING else GOLD)
		var look := Vector2(owl.facing * 4.0, 5.0) if not owl.is_open() else Vector2.from_angle(_time * 9.0 * side) * 6.0
		batch.add(OrganicShape.ellipse(eye + look, Vector2(8.5, 9.5), 0.0, 18), EDGE)
		batch.add(OrganicShape.ellipse(eye + look + Vector2(-2.5, -3.5), Vector2(2.8, 3.2), 0.0, 10), Color.WHITE)
		if not owl.is_open():
			batch.add_line(eye + Vector2(-side * 21.0, -9.0), eye + Vector2(side * 22.0, -23.0), EDGE, 7.0)
	batch.add(PackedVector2Array([Vector2(-12.0, -4.0), Vector2(12.0, -4.0), Vector2(0.0, 31.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-8.0, -1.5), Vector2(8.0, -1.5), Vector2(0.0, 24.0)]), Color("ffab3a"))
	# A tiny crown, slightly crooked, because she is the queen of the night.
	var crown := Transform2D(0.16, Vector2(0.0, -48.0))
	batch.add(crown * PackedVector2Array([Vector2(-19.0, 5.0), Vector2(-23.0, -17.0), Vector2(23.0, -17.0), Vector2(19.0, 5.0)]), EDGE)
	for index: int in 3:
		var x: float = (index - 1) * 13.0
		batch.add(crown * PackedVector2Array([Vector2(x - 7.0, -1.0), Vector2(x * 1.25, -21.0), Vector2(x + 7.0, -1.0)]), GOLD)
	batch.add(crown * PackedVector2Array([Vector2(-16.0, 2.0), Vector2(-17.5, -6.0), Vector2(17.5, -6.0), Vector2(16.0, 2.0)]), GOLD)

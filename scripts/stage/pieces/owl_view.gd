class_name OwlView
extends PieceView
## The Midnight Owl: huge eyes, wide wings, and claws that get stuck in the ground.

const UNIT: float = 66.0
## Wings from low to high.
const LOW: int = 0
const HIGH: int = 3
const FOLDED: int = 4
const STUNNED: int = 5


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
	batch.draw_on(self)
	var cell: int = clampi(roundi(remap(beat, -1.0, 1.4, LOW, HIGH)), LOW, HIGH)
	if spread < 1.0:
		cell = FOLDED
	elif owl.is_away() or owl.is_open():
		cell = STUNNED
	Sculpture.draw(self, &"owl", cell, Transform2D(lean, size, 0.0, middle), UNIT, _get_light(0.1))
	batch = PolygonBatch.new()
	if owl.is_open():
		RulerPainter.add_stars(batch, Vector2(middle.x, -30.0), 66.0, _time)
		RulerPainter.add_arrow(batch, Vector2(middle.x, -80.0 + sin(_time * 8.0) * 9.0))
	if not owl.is_beaten():
		RulerPainter.add_health(batch, Vector2(middle.x, -128.0 if owl.is_open() else -52.0), owl.health)
	batch.draw_on(self)


func _add_aim(batch: PolygonBatch, x: float, floor_y: float) -> void:
	batch.add(PackedVector2Array([Vector2(x - 62.0, 90.0), Vector2(x + 62.0, 90.0), Vector2(x + 62.0, floor_y), Vector2(x - 62.0, floor_y)]), Color(1.0, 0.3, 0.3, 0.1 + 0.08 * sin(_time * 40.0)))
	batch.add(OrganicShape.ellipse(Vector2(x, floor_y), Vector2(66.0, 9.0), 0.0, 24), Color(1.0, 0.3, 0.3, 0.55))

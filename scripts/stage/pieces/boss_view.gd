class_name BossView
extends PieceView
## The Grand Grump: a very large, very old toad who found a crown.

const UNIT: float = 64.0

var _spikes: float = 1.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1


func sync(delta: float) -> void:
	var boss: BossModel = model
	var is_soft: bool = boss.state >= BossModel.State.DIZZY
	_spikes = move_toward(_spikes, 0.0 if is_soft else 1.0, delta * 6.0)
	super(delta)


func _draw() -> void:
	var boss: BossModel = model
	if boss.state == BossModel.State.ABOVE:
		return
	var batch := PolygonBatch.new()
	var floor_y: float = Playfield.FLOOR_ROW * Playfield.CELL - position.y
	var middle: float = model.rect.size.x * 0.5
	var height: float = maxf(floor_y - model.rect.size.y, 0.0)
	RulerPainter.add_shadow(batch, middle, floor_y, 86.0, height)
	var squash := Vector2.ONE
	var lean: float = 0.0
	var fade: float = 1.0
	var rise: float = 0.0
	match boss.state:
		BossModel.State.CROUCHING:
			var share: float = minf(boss.time / BossModel.CROUCH_TIME, 1.0)
			squash = Vector2(1.0 + 0.16 * share, 1.0 - 0.24 * share)
		BossModel.State.LEAPING, BossModel.State.DROPPING:
			squash = Vector2(0.93, 1.1)
			lean = boss.facing * 0.08
		BossModel.State.THINKING:
			squash += Vector2(0.2, -0.24) * exp(-boss.time * 9.0) * cos(boss.time * 24.0)
		BossModel.State.SNORTING:
			lean = -boss.facing * 0.13 + sin(_time * 50.0) * 0.015
		BossModel.State.CHARGING:
			lean = boss.facing * 0.24
		BossModel.State.DIZZY:
			squash = Vector2(1.13, 0.82 + 0.02 * sin(_time * 5.0))
			lean = sin(_time * 3.4) * 0.09
		BossModel.State.HURT:
			squash = Vector2(1.3, 0.55).lerp(Vector2.ONE, minf(boss.time * 1.6, 1.0))
		BossModel.State.BEATEN:
			var share: float = minf(boss.time / BossModel.FAREWELL_TIME, 1.0)
			squash = Vector2.ONE * (1.0 - share * share)
			lean = share * 9.0
			rise = 150.0 * share
			fade = 1.0 - share * 0.4
	batch.draw_on(self)
	var place := Transform2D(lean, squash * Vector2(boss.facing, 1.0), 0.0, Vector2(middle, model.rect.size.y - rise))
	# He turns red when he is hurt.
	var tint: Color = _get_light(0.1).lerp(Color("ff8a70"), 0.22 * (BossModel.HEALTH - boss.health))
	Sculpture.draw(self, &"toad", _get_cell(boss), place, UNIT, Color(tint, fade))
	batch = PolygonBatch.new()
	if boss.state == BossModel.State.DIZZY:
		RulerPainter.add_stars(batch, Vector2(middle, -42.0), 74.0, _time)
		RulerPainter.add_arrow(batch, Vector2(middle, -92.0 + sin(_time * 8.0) * 9.0))
	if boss.state == BossModel.State.SNORTING or boss.state == BossModel.State.CHARGING:
		for index: int in 4:
			var life: float = fposmod(_time * 2.4 + index * 0.25, 1.0)
			batch.add(OrganicShape.ellipse(Vector2(middle - boss.facing * (60.0 + life * 90.0), model.rect.size.y - 8.0 - life * 22.0), Vector2(16.0, 12.0) * (0.5 + life), 0.0, 14), Color(1.0, 1.0, 1.0, 0.5 * (1.0 - life)))
	if boss.state != BossModel.State.BEATEN:
		RulerPainter.add_health(batch, Vector2(middle, -78.0 if boss.state != BossModel.State.DIZZY else -140.0), boss.health)
	batch.draw_on(self)


## The spikes of his crown come out whenever he pays attention.
func _get_cell(boss: BossModel) -> int:
	if boss.state == BossModel.State.HURT or boss.state == BossModel.State.BEATEN:
		return 4
	if boss.state == BossModel.State.DIZZY or _spikes < 0.5:
		return 3
	if boss.state == BossModel.State.CHARGING:
		return 1 if fposmod(_time * 5.0, 1.0) < 0.5 else 2
	return 0

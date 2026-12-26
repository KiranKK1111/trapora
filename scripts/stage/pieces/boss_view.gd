class_name BossView
extends PieceView
## The Grand Grump: a very large, very round king with very small feet and no patience at all.

const SKIN := Color("7fbf6a")
const BELLY := Color("d8e8a0")
const ROBE := Color("b8294f")
const GOLD := Color("ffcf4a")
const EDGE := Color("1c1028")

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
	batch.transform = Transform2D(lean, squash, 0.0, Vector2(middle, model.rect.size.y - rise))
	_add_body(batch, boss, fade)
	batch.transform = Transform2D.IDENTITY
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


func _add_body(batch: PolygonBatch, boss: BossModel, fade: float) -> void:
	var side: float = boss.facing
	var skin: Color = SKIN.lerp(Color("e0563a"), 0.28 * (BossModel.HEALTH - boss.health)) * Color(1.0, 1.0, 1.0, fade)
	var is_running: bool = boss.state == BossModel.State.CHARGING
	for index: int in 2:
		var step: float = sin(_time * 26.0 + PI * index) * 18.0 if is_running else 0.0
		batch.add(OrganicShape.ellipse(Vector2((index * 2 - 1) * 38.0 + step, -7.0), Vector2(27.0, 13.0), 0.0, 18), EDGE)
		batch.add(OrganicShape.ellipse(Vector2((index * 2 - 1) * 38.0 + step, -9.0), Vector2(23.0, 9.0), 0.0, 18), skin.darkened(0.25))
	# The robe trails behind him.
	batch.add(PackedVector2Array([Vector2(-side * 20.0, -88.0), Vector2(-side * 74.0, -62.0), Vector2(-side * (104.0 + 6.0 * sin(_time * 5.0)), -6.0), Vector2(-side * 20.0, -8.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-side * 20.0, -82.0), Vector2(-side * 70.0, -58.0), Vector2(-side * (96.0 + 6.0 * sin(_time * 5.0)), -11.0), Vector2(-side * 20.0, -13.0)]), ROBE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -56.0), Vector2(80.0, 54.0), 0.0, 36), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -56.0), Vector2(75.0, 49.0), 0.0, 36), skin)
	batch.add(OrganicShape.ellipse(Vector2(-side * 14.0, -82.0), Vector2(44.0, 16.0), -side * 0.12, 24), Color(1.0, 1.0, 1.0, 0.16 * fade))
	batch.add(OrganicShape.ellipse(Vector2(side * 16.0, -36.0), Vector2(50.0, 27.0), 0.0, 28), BELLY)
	for wart: Vector3 in [Vector3(-48.0, -72.0, 7.0), Vector3(-60.0, -50.0, 5.0), Vector3(-34.0, -34.0, 6.0)]:
		batch.add(OrganicShape.ellipse(Vector2(wart.x * side, wart.y), Vector2(wart.z, wart.z * 0.8), 0.0, 10), skin.darkened(0.2))
	_add_face(batch, boss, side)
	_add_crown(batch, side)


func _add_face(batch: PolygonBatch, boss: BossModel, side: float) -> void:
	var is_dizzy: bool = boss.state == BossModel.State.DIZZY
	var is_hurt: bool = boss.state == BossModel.State.HURT or boss.state == BossModel.State.BEATEN
	for index: int in 2:
		var eye := Vector2(side * 24.0 + (index * 2 - 1) * 21.0, -78.0)
		batch.add(OrganicShape.ellipse(eye, Vector2(20.0, 21.0), 0.0, 22), EDGE)
		batch.add(OrganicShape.ellipse(eye, Vector2(16.5, 17.5), 0.0, 22), Color("fffbe8"))
		if is_hurt:
			batch.add_line(eye + Vector2(-9.0, -9.0), eye + Vector2(9.0, 9.0), EDGE, 5.0)
			batch.add_line(eye + Vector2(-9.0, 9.0), eye + Vector2(9.0, -9.0), EDGE, 5.0)
		elif is_dizzy:
			var line := PackedVector2Array()
			for point: int in 16:
				line.append(eye + Vector2.from_angle(point * 0.85 + _time * 7.0) * point * 0.9)
			batch.add_polyline(line, EDGE, 3.0)
		else:
			batch.add(OrganicShape.ellipse(eye + Vector2(side * 6.0, 2.0), Vector2(7.0, 9.0), 0.0, 14), EDGE)
			batch.add(OrganicShape.ellipse(eye + Vector2(side * 4.0, -2.0), Vector2(2.4, 3.0), 0.0, 8), Color.WHITE)
			var inner: float = 1.0 - index * 2.0
			batch.add_line(eye + Vector2(-20.0 * inner, -23.0), eye + Vector2(17.0 * inner, -10.0), EDGE, 9.0)
	var mouth := Vector2(side * 24.0, -39.0)
	if is_dizzy or is_hurt:
		batch.add(OrganicShape.ellipse(mouth, Vector2(17.0, 11.0), 0.0, 18), EDGE)
		batch.add(OrganicShape.ellipse(mouth + Vector2(side * 4.0, 7.0), Vector2(9.0, 10.0), 0.0, 14), Color("ff8a94"))
		return
	batch.add(OrganicShape.ellipse(mouth, Vector2(40.0, 13.0), 0.0, 22), EDGE)
	for index: int in 5:
		var x: float = (index - 2) * 13.0
		var way: float = 1.0 if index % 2 == 0 else -1.0
		batch.add(PackedVector2Array([mouth + Vector2(x - 7.0, 11.0 * way), mouth + Vector2(x + 7.0, 11.0 * way), mouth + Vector2(x, -4.0 * way)]), Color("fffbe8"))


## Spikes come out of the crown whenever he pays attention.
func _add_crown(batch: PolygonBatch, side: float) -> void:
	var foot := Vector2(-side * 2.0, -101.0)
	for index: int in 5:
		var x: float = (index - 2) * 17.0
		var length: float = 34.0 * _spikes
		if length > 2.0:
			batch.add(PackedVector2Array([foot + Vector2(x - 9.0, -8.0), foot + Vector2(x * 1.35, -24.0 - length), foot + Vector2(x + 9.0, -8.0)]), EDGE)
			batch.add(PackedVector2Array([foot + Vector2(x - 6.0, -10.0), foot + Vector2(x * 1.35, -18.0 - length), foot + Vector2(x + 6.0, -10.0)]), _theme.thorn_tip)
	batch.add(PackedVector2Array([foot + Vector2(-46.0, 8.0), foot + Vector2(-48.0, -17.0), foot + Vector2(48.0, -17.0), foot + Vector2(46.0, 8.0)]), EDGE)
	for index: int in 4:
		var x: float = (index - 1.5) * 24.0
		batch.add(PackedVector2Array([foot + Vector2(x - 13.0, -13.0), foot + Vector2(x, -34.0), foot + Vector2(x + 13.0, -13.0)]), EDGE)
		batch.add(PackedVector2Array([foot + Vector2(x - 9.5, -12.0), foot + Vector2(x, -28.0), foot + Vector2(x + 9.5, -12.0)]), GOLD)
	batch.add(PackedVector2Array([foot + Vector2(-42.0, 4.5), foot + Vector2(-44.0, -13.5), foot + Vector2(44.0, -13.5), foot + Vector2(42.0, 4.5)]), GOLD)
	batch.add(PackedVector2Array([foot + Vector2(-42.0, 4.5), foot + Vector2(-42.5, -1.0), foot + Vector2(42.5, -1.0), foot + Vector2(42.0, 4.5)]), GOLD.darkened(0.25))
	for index: int in 3:
		batch.add(OrganicShape.ellipse(foot + Vector2((index - 1) * 26.0, -5.0), Vector2(5.0, 5.5), 0.0, 12), ROBE if index != 1 else Color("4fc8ff"))

class_name DecorTreasury
extends RefCounted
## Made things for [DecorPainter]. Every painter stands on the origin and grows upwards.


static func add_urn(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 2:
		var x: float = (index * 46.0 - 18.0) * size
		var tall: float = rng.randf_range(40.0, 58.0) * size * (1.2 - index * 0.4)
		var clay: Color = theme.accent.lerp(theme.stone, 0.45)
		var pot: PackedVector2Array = [Vector2(x - tall * 0.2, 4.0), Vector2(x - tall * 0.4, -tall * 0.45), Vector2(x - tall * 0.3, -tall * 0.75), Vector2(x - tall * 0.16, -tall * 0.85), Vector2(x - tall * 0.24, -tall),
				Vector2(x + tall * 0.24, -tall), Vector2(x + tall * 0.16, -tall * 0.85), Vector2(x + tall * 0.3, -tall * 0.75), Vector2(x + tall * 0.4, -tall * 0.45), Vector2(x + tall * 0.2, 4.0)]
		batch.add_shape(pot, OrganicShape.vertical_gradient(pot, clay.lightened(0.15), clay.darkened(0.35), -tall, 4.0))
		batch.add_line(Vector2(x - tall * 0.38, -tall * 0.5), Vector2(x + tall * 0.38, -tall * 0.5), theme.mushroom, 5.0 * size)
		batch.add_line(Vector2(x - tall * 0.34, -tall * 0.35), Vector2(x + tall * 0.34, -tall * 0.35), theme.cover_highlight, 2.6 * size)


static func add_stone_lantern(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var stone: Color = theme.stone.lightened(0.1)
	_add_box(batch, Vector2(0.0, 4.0), 42.0 * size, 11.0 * size, stone.darkened(0.2))
	_add_box(batch, Vector2(0.0, -6.0 * size), 14.0 * size, 38.0 * size, stone.darkened(0.08))
	_add_box(batch, Vector2(0.0, -42.0 * size), 40.0 * size, 7.0 * size, stone)
	_add_box(batch, Vector2(0.0, -48.0 * size), 30.0 * size, 22.0 * size, stone.darkened(0.15))
	_add_glow(batch, Vector2(0.0, -59.0) * size, 40.0 * size, theme.accent)
	_add_box(batch, Vector2(0.0, -51.0 * size), 16.0 * size, 16.0 * size, theme.accent.lightened(0.45))
	batch.add([Vector2(-32.0, -68.0) * size, Vector2(-9.0, -84.0) * size, Vector2(9.0, -84.0) * size, Vector2(32.0, -68.0) * size, Vector2(22.0, -66.0) * size, Vector2(-22.0, -66.0) * size], stone)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -88.0) * size, Vector2(6.0, 7.0) * size, 0.0, 12), stone.darkened(0.1))


static func add_banner(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(100.0, 130.0) * size
	batch.add_line(Vector2(0.0, 5.0), Vector2(0.0, -tall), theme.roots.lightened(0.15), 6.5 * size)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -tall), Vector2.ONE * 6.5 * size, 0.0, 14), Color("ffd05e"))
	var cloth: PackedVector2Array = [Vector2(4.0 * size, -tall * 0.95), Vector2(44.0 * size, -tall * 0.93), Vector2(42.0 * size, -tall * 0.4), Vector2(23.0 * size, -tall * 0.5), Vector2(4.0 * size, -tall * 0.4)]
	batch.add_shape(cloth, OrganicShape.vertical_gradient(cloth, theme.mushroom.lightened(0.1), theme.mushroom.darkened(0.25), -tall, -tall * 0.4))
	batch.add_line(Vector2(4.0 * size, -tall * 0.88), Vector2(44.0 * size, -tall * 0.86), theme.accent, 4.0 * size)
	batch.add(OrganicShape.ellipse(Vector2(23.5 * size, -tall * 0.69), Vector2.ONE * 9.0 * size, 0.0, 18), theme.accent.lightened(0.25))


static func add_torch(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(62.0, 84.0) * size
	batch.add_line(Vector2(0.0, 5.0), Vector2(0.0, -tall), theme.roots.lightened(0.1), 9.0 * size)
	batch.add([Vector2(-15.0 * size, -tall - 6.0 * size), Vector2(15.0 * size, -tall - 6.0 * size), Vector2(8.0 * size, -tall + 10.0 * size), Vector2(-8.0 * size, -tall + 10.0 * size)], theme.stone)
	var fire := Vector2(0.0, -tall - 18.0 * size)
	_add_glow(batch, fire, 52.0 * size, Color("ff9a3c"))
	var heat: Array[Color] = [Color("ff7a2e"), Color("ffb23e"), Color("fff0a8")]
	for flame: int in 3:
		var half: float = (15.0 - flame * 4.5) * size
		batch.add([fire + Vector2(-half, 6.0 * size), fire + Vector2(-half * 0.7, -half * 0.7), fire + Vector2(half * 0.1, -half * 2.0), fire + Vector2(half * 0.8, -half * 0.5), fire + Vector2(half, 6.0 * size), fire + Vector2(0.0, 12.0 * size)],
				heat[flame])


static func add_topiary(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	_add_box(batch, Vector2(0.0, 5.0), 34.0 * size, 24.0 * size, theme.mushroom.darkened(0.3))
	_add_box(batch, Vector2(0.0, -15.0 * size), 40.0 * size, 6.0 * size, theme.mushroom.darkened(0.1))
	for ball: int in 3:
		var radius: float = (25.0 - ball * 6.0) * size
		var at := Vector2(0.0, (-42.0 - ball * 32.0 + ball * ball * 2.5) * size)
		var shape: PackedVector2Array = OrganicShape.ellipse(at, Vector2.ONE * radius, 0.0, 24)
		batch.add_shape(shape, OrganicShape.vertical_gradient(shape, theme.cover_highlight, theme.cover.darkened(0.35), at.y - radius, at.y + radius))


static func add_barrel(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var wood: Color = theme.roots.lerp(Color("a5683a"), 0.65)
	for index: int in 2:
		var x: float = (index * 47.0 - 22.0) * size
		var tall: float = (56.0 if index == 0 else rng.randf_range(40.0, 50.0)) * size
		var half: float = tall * 0.38
		var barrel: PackedVector2Array = [Vector2(x - half * 0.8, 4.0), Vector2(x - half, -tall * 0.5), Vector2(x - half * 0.8, -tall), Vector2(x + half * 0.8, -tall), Vector2(x + half, -tall * 0.5), Vector2(x + half * 0.8, 4.0)]
		batch.add_shape(barrel, OrganicShape.vertical_gradient(barrel, wood.lightened(0.15), wood.darkened(0.3), -tall, 4.0))
		for plank: int in 3:
			batch.add_line(Vector2(x + (plank - 1) * half * 0.5, 2.0), Vector2(x + (plank - 1) * half * 0.5, -tall), wood.darkened(0.3), 2.0)
		for ring: float in [0.18, 0.78]:
			batch.add_line(Vector2(x - half * 0.95, -tall * ring), Vector2(x + half * 0.95, -tall * ring), theme.stone.lightened(0.2), 5.0 * size)
		batch.add(OrganicShape.ellipse(Vector2(x, -tall), Vector2(half * 0.8, 4.0 * size), 0.0, 16), wood.darkened(0.35))


static func add_anchor(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var iron: Color = theme.stone.lerp(theme.body_bottom, 0.35)
	batch.add_line(Vector2(0.0, 0.0), Vector2(8.0, -76.0) * size, iron, 9.0 * size)
	batch.add_line(Vector2(-13.0, -60.0) * size, Vector2(27.0, -64.0) * size, iron, 7.0 * size)
	var ring: PackedVector2Array = OrganicShape.ellipse(Vector2(9.0, -86.0) * size, Vector2(9.0, 9.0) * size, 0.0, 16)
	ring.append(ring[0])
	batch.add_polyline(ring, iron, 5.0 * size)
	var hook := PackedVector2Array()
	for step: int in 11:
		hook.append(Vector2(0.0, -30.0) * size + Vector2.from_angle(lerpf(0.12, PI - 0.12, step / 10.0)) * 36.0 * size)
	batch.add_polyline(hook, iron, 9.0 * size)
	batch.add_polyline([Vector2(9.0, -86.0) * size, Vector2(30.0, -40.0) * size, Vector2(52.0, -10.0) * size, Vector2(70.0, 2.0) * size], theme.accent.darkened(0.15), 4.0 * size)


static func add_neon_sign(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(92.0, 122.0) * size
	var tint: Color = theme.accent if rng.randf() < 0.5 else theme.mushroom
	batch.add_line(Vector2(0.0, 5.0), Vector2(0.0, -tall + 30.0 * size), theme.stone.darkened(0.3), 7.0 * size)
	_add_box(batch, Vector2(0.0, -tall + 42.0 * size), 66.0 * size, 48.0 * size, theme.body_bottom.darkened(0.3))
	var center := Vector2(0.0, -tall + 18.0 * size)
	var line: PackedVector2Array
	match rng.randi_range(0, 2):
		0:
			line = [Vector2(-20.0, 0.0), Vector2(14.0, 0.0), Vector2(2.0, -12.0), Vector2(20.0, 0.0), Vector2(2.0, 12.0), Vector2(14.0, 0.0)]
		1:
			line = OrganicShape.ellipse(Vector2.ZERO, Vector2(14.0, 14.0), 0.0, 18)
			line.append(line[0])
		2:
			line = [Vector2(5.0, -16.0), Vector2(-8.0, 2.0), Vector2(1.0, 2.0), Vector2(-5.0, 16.0), Vector2(9.0, -3.0), Vector2(0.0, -3.0), Vector2(5.0, -16.0)]
	line = Transform2D(0.0, Vector2.ONE * size, 0.0, center) * line
	_add_glow(batch, center, 48.0 * size, tint)
	batch.add_polyline(line, Color(tint, 0.35), 10.0 * size)
	batch.add_polyline(line, tint.lightened(0.45), 3.6 * size)
	var frame: PackedVector2Array = [center + Vector2(-33.0, -24.0) * size, center + Vector2(33.0, -24.0) * size, center + Vector2(33.0, 24.0) * size, center + Vector2(-33.0, 24.0) * size, center + Vector2(-33.0, -24.0) * size]
	batch.add_polyline(frame, tint, 3.0 * size)


static func add_hydrant(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var tint: Color = theme.mushroom.darkened(0.12)
	_add_box(batch, Vector2(0.0, 5.0), 34.0 * size, 9.0 * size, tint.darkened(0.25))
	_add_box(batch, Vector2(0.0, 0.0), 24.0 * size, 42.0 * size, tint)
	_add_box(batch, Vector2(0.0, -22.0 * size), 44.0 * size, 12.0 * size, tint.darkened(0.1))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -42.0) * size, Vector2(14.0, 12.0) * size, 0.0, 18), tint.lightened(0.12))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -28.0) * size, Vector2(6.0, 6.0) * size, 0.0, 14), theme.accent)


static func add_pumpkin(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var center := Vector2(0.0, -21.0) * size
	var skin: Color = Color("f08a2c").lerp(theme.accent, 0.25)
	for rib: int in [0, 4, 1, 3, 2]:
		batch.add(OrganicShape.ellipse(center + Vector2((rib - 2) * 11.0, 0.0) * size, Vector2(15.0, 25.0 - absf(rib - 2.0) * 2.0) * size, 0.0, 20), skin.darkened(0.08 * absf(rib - 2.0)))
	batch.add_line(center + Vector2(0.0, -22.0) * size, center + Vector2(6.0, -36.0) * size, theme.cover.darkened(0.2), 7.0 * size)
	if rng.randf() < 0.65:
		_add_glow(batch, center, 46.0 * size, Color("ffd257"))
		for side: float in [-1.0, 1.0]:
			batch.add([center + Vector2(side * 16.0, -3.0) * size, center + Vector2(side * 10.0, -14.0) * size, center + Vector2(side * 4.0, -3.0) * size], Color("fff0a0"))
		batch.add([center + Vector2(-17.0, 4.0) * size, center + Vector2(-8.0, 8.0) * size, center + Vector2(-4.0, 5.0) * size, center + Vector2(4.0, 9.0) * size, center + Vector2(8.0, 5.0) * size, center + Vector2(17.0, 4.0) * size,
				center + Vector2(9.0, 15.0) * size, center + Vector2(-9.0, 15.0) * size], Color("fff0a0"))


static func add_gravestone(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var stone: Color = theme.stone.lightened(0.05)
	var turn := Transform2D(rng.randf_range(-0.13, 0.13), Vector2.ZERO)
	var outline := PackedVector2Array([Vector2(23.0, 8.0) * size, Vector2(-23.0, 8.0) * size])
	for step: int in 11:
		outline.append(Vector2(0.0, -40.0) * size + Vector2.from_angle(PI + PI * step / 10.0) * 23.0 * size)
	outline = turn * outline
	batch.add_shape(outline, OrganicShape.vertical_gradient(outline, stone.lightened(0.15), stone.darkened(0.3), -62.0 * size, 8.0))
	for line: int in 3:
		var half: float = (12.0 - line * 3.0) * size
		batch.add_line(turn * Vector2(-half, (-41.0 + line * 10.0) * size), turn * Vector2(half, (-41.0 + line * 10.0) * size), stone.darkened(0.35), 3.4 * size)


static func add_hay(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var straw: Color = Color("e9bd5b").lerp(theme.accent, 0.12)
	var center := Vector2(0.0, -29.0) * size
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * 33.0 * size, 0.0, 28), straw.darkened(0.2))
	for ring: int in 4:
		var line: PackedVector2Array = OrganicShape.ellipse(center, Vector2.ONE * (30.0 - ring * 7.5) * size, 0.0, 22)
		line.append(line[0])
		batch.add_polyline(line, straw.lightened(0.12 * (ring % 2)), 5.0 * size)
	for blade: int in 9:
		var way := Vector2.from_angle(rng.randf_range(0.0, TAU))
		batch.add_line(center + way * 29.0 * size, center + way * 39.0 * size, straw.lightened(0.2), 2.0)


static func add_toy_blocks(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tints: Array[Color] = [theme.accent, theme.mushroom, theme.cover_highlight, Color("ffd257")]
	var side: float = 36.0 * size
	for index: int in 3:
		var at: Vector2 = [Vector2(-side * 0.55, 0.0), Vector2(side * 0.55, 0.0), Vector2(rng.randf_range(-5.0, 5.0), -side)][index]
		var tint: Color = tints[rng.randi_range(0, 3)]
		_add_box(batch, at + Vector2(0.0, 4.0), side * 0.97, side * 0.97, tint.darkened(0.25))
		_add_box(batch, at + Vector2(0.0, 4.0 - side * 0.09), side * 0.8, side * 0.8, tint)
		batch.add(OrganicShape.ellipse(at + Vector2(0.0, 4.0 - side * 0.48), Vector2.ONE * side * 0.22, 0.0, 3 + rng.randi_range(0, 2) * 7), tint.lightened(0.55))


static func add_ball(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var radius: float = rng.randf_range(24.0, 34.0) * size
	var center := Vector2(0.0, 3.0 - radius)
	var turn: float = rng.randf_range(0.0, TAU)
	var tints: Array[Color] = [theme.accent, Color("fff6ec"), theme.mushroom, Color("fff6ec"), theme.cover_highlight, Color("fff6ec")]
	for part: int in 6:
		var wedge := PackedVector2Array([center])
		for step: int in 7:
			wedge.append(center + Vector2.from_angle(turn + TAU * (part + step / 6.0) / 6.0) * radius)
		batch.add(wedge, tints[part])
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * 0.2, 0.0, 14), theme.mushroom)
	batch.add(OrganicShape.ellipse(center - Vector2(0.4, 0.45) * radius, Vector2(0.24, 0.14) * radius, -0.7, 12), Color(1.0, 1.0, 1.0, 0.65))


static func add_pinwheel(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var hub := Vector2(0.0, -rng.randf_range(76.0, 104.0) * size)
	batch.add_line(Vector2(0.0, 5.0), hub, Color("fff3e2").darkened(0.1), 5.5 * size)
	var turn: float = rng.randf_range(0.0, TAU)
	var tints: Array[Color] = [theme.accent, theme.mushroom, Color("ffd257"), theme.cover_highlight]
	for sail: int in 4:
		var way: Vector2 = Vector2.from_angle(turn + PI * 0.5 * sail) * 34.0 * size
		batch.add([hub, hub + way, hub + way * 0.62 + way.orthogonal() * 0.52], tints[sail])
		batch.add([hub, hub + way * 0.62 + way.orthogonal() * 0.52, hub + way * 0.25 + way.orthogonal() * 0.4], tints[sail].darkened(0.25))
	batch.add(OrganicShape.ellipse(hub, Vector2.ONE * 5.5 * size, 0.0, 12), Color("fff3e2"))


static func add_honey_jar(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var honey := Color("ffb52e")
	var jar: PackedVector2Array = [Vector2(-22.0, 4.0) * size, Vector2(-28.0, -12.0) * size, Vector2(-27.0, -38.0) * size, Vector2(-17.0, -48.0) * size, Vector2(17.0, -48.0) * size, Vector2(27.0, -38.0) * size, Vector2(28.0, -12.0) * size, Vector2(22.0, 4.0) * size]
	batch.add_shape(jar, OrganicShape.vertical_gradient(jar, honey.lightened(0.3), honey.darkened(0.28), -48.0 * size, 4.0))
	_add_box(batch, Vector2(0.0, -48.0 * size), 42.0 * size, 10.0 * size, theme.mushroom)
	_add_box(batch, Vector2(0.0, -13.0 * size), 34.0 * size, 17.0 * size, Color("fff3d8"))
	batch.add([Vector2(-7.0, -21.0) * size, Vector2(0.0, -27.0) * size, Vector2(7.0, -21.0) * size, Vector2(0.0, -15.0) * size], honey.darkened(0.15))
	batch.add_line(Vector2(-20.0, -36.0) * size, Vector2(-21.0, -14.0) * size, Color(1.0, 1.0, 1.0, 0.5), 4.0 * size)


static func add_comb(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for cell: Vector2 in [Vector2(-1.0, 0.0), Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(-0.5, 1.0), Vector2(0.5, 1.0), Vector2(0.0, 2.0)]:
		var center: Vector2 = Vector2(cell.x * 31.0, -13.0 - cell.y * 27.0) * size
		var honey: Color = theme.accent.lightened(0.25) if rng.randf() < 0.6 else theme.accent.darkened(0.45)
		batch.add(OrganicShape.ellipse(center, Vector2.ONE * 18.4 * size, PI / 6.0, 6), theme.accent.darkened(0.2))
		batch.add(OrganicShape.ellipse(center, Vector2.ONE * 13.5 * size, PI / 6.0, 6), honey)


static func add_paper_lantern(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(98.0, 126.0) * size
	batch.add_line(Vector2(0.0, 5.0), Vector2(0.0, -tall), theme.roots.lightened(0.12), 6.0 * size)
	batch.add_line(Vector2(0.0, -tall), Vector2(34.0 * size, -tall - 5.0 * size), theme.roots.lightened(0.12), 5.0 * size)
	var center := Vector2(33.0 * size, -tall + 27.0 * size)
	var tint: Color = theme.accent if rng.randf() < 0.55 else theme.mushroom
	batch.add_line(Vector2(33.0 * size, -tall - 5.0 * size), center, theme.roots, 2.0)
	_add_glow(batch, center, 50.0 * size, tint)
	var paper: PackedVector2Array = OrganicShape.ellipse(center, Vector2(17.0, 21.0) * size, 0.0, 20)
	batch.add_shape(paper, OrganicShape.vertical_gradient(paper, tint, tint.lightened(0.55), center.y - 20.0 * size, center.y + 20.0 * size))
	for line: int in 3:
		var half: float = (16.0 if line == 1 else 13.0) * size
		batch.add_line(center + Vector2(-half, (line - 1) * 9.0 * size), center + Vector2(half, (line - 1) * 9.0 * size), tint.darkened(0.2), 1.6)
	for y: float in [-21.0, 21.0]:
		batch.add_line(center + Vector2(-8.0, y) * size, center + Vector2(8.0, y) * size, theme.roots, 4.5 * size)


const PIXEL: float = 9.0
## Drawn with one letter per pixel: a accent, m mushroom, c cover, h cover highlight, s stone, y yellow, w white.
const PIXEL_FLOWER: Array[String] = ["..aa..", ".ayya.", ".ayya.", "..aa..", "..c...", "c.c.c.", ".ccc..", "..c..."]
const PIXEL_BUSH: Array[String] = ["...hhh...", "..hhhhc..", ".hhmhhcc.", "hhhhhccmc", "hmhhccccc", "ccccccccc"]
const PIXEL_CRATE: Array[String] = ["yyyyyy", "ysaasy", "yasasy", "yaassy", "ysaasy", "yyyyyy"]


static func add_pixel_flower(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_FLOWER)


static func add_pixel_bush(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_BUSH)


static func add_pixel_crate(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_CRATE)


static func _add_pixels(batch: PolygonBatch, theme: WorldTheme, rows: Array[String]) -> void:
	var paints: Dictionary[String, Color] = { "a": theme.accent, "m": theme.mushroom, "c": theme.cover, "h": theme.cover_highlight, "s": theme.stone, "y": Color("ffd257"), "w": Color.WHITE }
	for row: int in rows.size():
		for column: int in rows[row].length():
			var key: String = rows[row][column]
			if key != ".":
				_add_box(batch, Vector2((column - rows[row].length() * 0.5 + 0.5) * PIXEL, (row - rows.size() + 1) * PIXEL), PIXEL + 0.5, PIXEL + 0.5, paints[key])


static func add_drum(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	_add_box(batch, Vector2(0.0, 4.0), 74.0 * size, 42.0 * size, theme.mushroom)
	for line: int in 6:
		var x: float = (line - 3) * 11.0
		batch.add_line(Vector2(x, -34.0 if line % 2 == 0 else 0.0) * size, Vector2(x + 11.0, 0.0 if line % 2 == 0 else -34.0) * size, theme.accent.lightened(0.3), 3.0 * size)
	for y: float in [0.0, -38.0]:
		batch.add_line(Vector2(-39.0, y) * size, Vector2(39.0, y) * size, Color("ffd257"), 7.0 * size)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -41.0) * size, Vector2(38.0, 7.0) * size, 0.0, 24), Color("fff3e2"))
	batch.add_line(Vector2(-10.0, -44.0) * size, Vector2(26.0, -72.0) * size, theme.roots.lightened(0.3), 4.5 * size)
	batch.add(OrganicShape.ellipse(Vector2(26.0, -72.0) * size, Vector2.ONE * 6.0 * size, 0.0, 12), theme.accent)


static func add_book_stack(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var y: float = 5.0
	var tints: Array[Color] = [theme.accent.darkened(0.2), theme.mushroom.darkened(0.15), theme.cover, theme.cover_highlight.darkened(0.2)]
	for index: int in rng.randi_range(3, 5):
		var wide: float = rng.randf_range(62.0, 88.0) * size
		var high: float = rng.randf_range(12.0, 18.0) * size
		var x: float = rng.randf_range(-7.0, 7.0)
		_add_box(batch, Vector2(x, y), wide, high, tints[(index + rng.randi_range(0, 1)) % 4])
		_add_box(batch, Vector2(x + wide * 0.06, y - high * 0.18), wide * 0.9, high * 0.64, Color("f7ead0"))
		_add_box(batch, Vector2(x - wide * 0.3, y), wide * 0.1, high, Color("ffd257"))
		y -= high


static func add_candle(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 3:
		var x: float = (index - 1) * 24.0 * size
		var tall: float = rng.randf_range(26.0, 62.0) * size
		var wax: PackedVector2Array = [Vector2(x - 8.0 * size, 4.0), Vector2(x - 8.0 * size, -tall), Vector2(x + 8.0 * size, -tall + 4.0), Vector2(x + 8.0 * size, 4.0)]
		batch.add_shape(wax, OrganicShape.vertical_gradient(wax, Color("fff1d4"), Color("fff1d4").lerp(theme.body_top, 0.5), -tall, 4.0))
		batch.add(OrganicShape.ellipse(Vector2(x - 6.0 * size, -tall * 0.72), Vector2(3.4, 9.0) * size, 0.0, 10), Color("fff8e8"))
		var fire := Vector2(x, -tall - 11.0 * size)
		_add_glow(batch, fire, 38.0 * size, theme.accent)
		batch.add(OrganicShape.ellipse(fire, Vector2(4.6, 9.5) * size, 0.0, 12), Color("ffc04a"))
		batch.add(OrganicShape.ellipse(fire + Vector2(0.0, 2.5) * size, Vector2(2.4, 5.0) * size, 0.0, 10), Color("fffbe0"))


static func add_inkpot(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var glass: Color = theme.mushroom.darkened(0.35)
	batch.add([Vector2(-26.0, 4.0) * size, Vector2(-24.0, -20.0) * size, Vector2(-11.0, -30.0) * size, Vector2(11.0, -30.0) * size, Vector2(24.0, -20.0) * size, Vector2(26.0, 4.0) * size], glass)
	_add_box(batch, Vector2(0.0, -29.0 * size), 27.0 * size, 8.0 * size, Color("ffd257").darkened(0.1))
	batch.add_line(Vector2(-18.0, -16.0) * size, Vector2(-19.0, -2.0) * size, Color(1.0, 1.0, 1.0, 0.4), 4.0 * size)
	var feather: PackedVector2Array = OrganicShape.tapered(Vector2(4.0, -40.0) * size, Vector2(30.0, -66.0) * size, Vector2(52.0, -112.0) * size, 25.0 * size, 3.0, 10)
	batch.add_shape(feather, OrganicShape.vertical_gradient(feather, Color.WHITE, theme.accent, -112.0 * size, -36.0 * size))
	batch.add_polyline([Vector2(0.0, -30.0) * size, Vector2(16.0, -58.0) * size, Vector2(50.0, -110.0) * size], theme.roots, 2.6)


static func add_coil(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(72.0, 100.0) * size
	_add_box(batch, Vector2(0.0, 5.0), 42.0 * size, 14.0 * size, theme.stone.darkened(0.25))
	batch.add_line(Vector2(0.0, 0.0), Vector2(0.0, -tall), theme.stone.darkened(0.1), 9.0 * size)
	for ring: int in 6:
		var y: float = -14.0 * size - ring * (tall - 26.0 * size) / 6.0
		batch.add_line(Vector2(-14.0 * size, y), Vector2(14.0 * size, y - 5.0 * size), Color("d98a4b").darkened(0.1 * (ring % 2)), 6.0 * size)
	var top := Vector2(0.0, -tall - 6.0 * size)
	_add_glow(batch, top, 50.0 * size, theme.accent)
	batch.add(OrganicShape.ellipse(top, Vector2.ONE * 14.0 * size, 0.0, 20), theme.stone.lightened(0.35))
	for side: float in [-1.0, 1.0]:
		batch.add_polyline([top + Vector2(side * 13.0, -4.0) * size, top + Vector2(side * 24.0, -16.0) * size, top + Vector2(side * 25.0, -5.0) * size, top + Vector2(side * 40.0, -20.0) * size], theme.accent.lightened(0.5), 2.8 * size)


static func add_idol(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var stone: Color = theme.stone.lightened(0.05)
	_add_box(batch, Vector2(0.0, 5.0), 60.0 * size, 12.0 * size, stone.darkened(0.25))
	var head: PackedVector2Array = [Vector2(-23.0, -6.0) * size, Vector2(-26.0, -60.0) * size, Vector2(-17.0, -80.0) * size, Vector2(17.0, -80.0) * size, Vector2(26.0, -60.0) * size, Vector2(23.0, -6.0) * size]
	batch.add_shape(head, OrganicShape.vertical_gradient(head, stone.lightened(0.15), stone.darkened(0.3), -80.0 * size, 0.0))
	_add_box(batch, Vector2(0.0, -56.0 * size), 48.0 * size, 9.0 * size, stone.darkened(0.12))
	for side: float in [-1.0, 1.0]:
		batch.add(OrganicShape.ellipse(Vector2(side * 11.0, -47.0) * size, Vector2(6.0, 5.0) * size, 0.0, 12), theme.body_bottom)
		batch.add(OrganicShape.ellipse(Vector2(side * 11.0, -47.0) * size, Vector2(2.8, 2.8) * size, 0.0, 10), theme.accent.lightened(0.3))
	_add_box(batch, Vector2(0.0, -28.0 * size), 11.0 * size, 24.0 * size, stone.lightened(0.05))
	_add_box(batch, Vector2(0.0, -15.0 * size), 27.0 * size, 6.0 * size, theme.body_bottom)
	batch.add(OrganicShape.ellipse(Vector2(-13.0, -80.0) * size, Vector2(16.0, 6.0) * size, 0.1, 14), theme.cover)


## A rectangle standing on [param foot].
static func _add_box(batch: PolygonBatch, foot: Vector2, wide: float, high: float, tint: Color) -> void:
	batch.add([foot + Vector2(-wide * 0.5, 0.0), foot + Vector2(-wide * 0.5, -high), foot + Vector2(wide * 0.5, -high), foot + Vector2(wide * 0.5, 0.0)], tint)


static func _add_glow(batch: PolygonBatch, center: Vector2, radius: float, tint: Color) -> void:
	for ring: int in 3:
		batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * (1.0 - ring * 0.24), 0.0, 20), Color(tint, 0.08))


static func add_bones(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var bone: Color = Color("f3e6cd").lerp(theme.body_top, 0.18)
	for index: int in 5:
		var x: float = (index - 2) * 23.0 * size
		var tall: float = (52.0 - absf(index - 2.0) * 9.0) * size
		batch.add(OrganicShape.tapered(Vector2(x, 4.0), Vector2(x - 17.0 * size, -tall * 0.75), Vector2(x + 9.0 * size, -tall), 8.0 * size, 2.5, 9), bone.darkened(0.06 * (index % 2)))
	batch.add_line(Vector2(-58.0, -2.0) * size, Vector2(58.0, -2.0) * size, bone.darkened(0.15), 7.0 * size)

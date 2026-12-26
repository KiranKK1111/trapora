class_name DecorPainter
extends RefCounted
## Small things that grow and stand on the ground. Each world has its own set. Nothing here affects play, so everything
## is darker or paler than the pieces that do.

enum Kind { FOREST, SNOW, MEADOW, CAVE, EMBER, CANDY, CLOCKWORK, COSMIC }

const VARIETY: int = 4


static func add(batch: PolygonBatch, theme: WorldTheme, choice: int, size: float, rng: RandomNumberGenerator) -> void:
	var painters: Array[Callable] = []
	match theme.decor:
		Kind.FOREST:
			painters = [_add_fern, _add_glowcaps, _add_bush, _add_bellflower]
		Kind.SNOW:
			painters = [_add_pine, _add_crystals, _add_snow_pile, _add_pine]
		Kind.MEADOW:
			painters = [_add_bush, _add_daisies, _add_fence, _add_daisies]
		Kind.CAVE:
			painters = [_add_crystals, _add_glowcaps, _add_glowcaps, _add_fern]
		Kind.EMBER:
			painters = [_add_crystals, _add_dead_tree, _add_bellflower, _add_dead_tree]
		Kind.CANDY:
			painters = [_add_lollipop, _add_cane, _add_bush, _add_lollipop]
		Kind.CLOCKWORK:
			painters = [_add_gear, _add_pipe, _add_lamp, _add_gear]
		Kind.COSMIC:
			painters = [_add_crystals, _add_bellflower, _add_orbit, _add_crystals]
	painters[choice].call(batch, theme, size, rng)


static func _add_fern(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 9:
		var lean: float = (index - 4) * 0.27 + rng.randf_range(-0.06, 0.06)
		var tip: Vector2 = Vector2(sin(lean) * 62.0, -cos(lean * 0.8) * 70.0 + absf(lean) * 18.0) * size
		var leaf: PackedVector2Array = OrganicShape.tapered(Vector2(index - 4.0, 4.0), tip * Vector2(0.35, 0.95), tip, 11.0 * size, 1.5, 7)
		batch.add_shape(leaf, OrganicShape.vertical_gradient(leaf, theme.cover.lerp(theme.cover_highlight, 0.45), theme.cover.darkened(0.5), -66.0 * size, 0.0))


static func _add_bush(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 5:
		var at := Vector2((index - 2) * 25.0, -14.0 - (2 - absi(index - 2)) * 15.0) * size
		var puff: PackedVector2Array = OrganicShape.ellipse(at, Vector2(30.0, 27.0) * size * rng.randf_range(0.85, 1.1), 0.0, 20)
		batch.add_shape(puff, OrganicShape.vertical_gradient(puff, theme.cover.lerp(theme.cover_highlight, 0.35), theme.cover.darkened(0.42), -62.0 * size, 2.0))
	for index: int in 5:
		var at := Vector2(rng.randf_range(-48.0, 48.0), rng.randf_range(-44.0, -12.0)) * size
		batch.add(OrganicShape.ellipse(at, Vector2(5.0, 5.0) * size, 0.0, 10), theme.accent)
		batch.add(OrganicShape.ellipse(at - Vector2(1.5, 1.5), Vector2(1.8, 1.8) * size, 0.0, 8), theme.accent.lightened(0.6))


static func _add_glowcaps(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 3:
		var foot := Vector2((index - 1) * 27.0 * size, 4.0)
		var tall: float = rng.randf_range(26.0, 62.0) * size
		var top := foot + Vector2(rng.randf_range(-7.0, 7.0), -tall)
		var half: float = tall * 0.42
		for ring: int in 3:
			batch.add(OrganicShape.ellipse(top, Vector2(half, half * 0.8) * (2.6 - ring * 0.6), 0.0, 20), Color(theme.accent, 0.06))
		batch.add_shape(OrganicShape.tapered(foot, foot.lerp(top, 0.5) + Vector2(4.0, 0.0), top, 8.0 * size, 5.0 * size, 6),
				_fill(14, theme.accent.lerp(theme.body_top, 0.7)))
		var cap := PackedVector2Array()
		for step: int in 13:
			cap.append(top + Vector2.from_angle(PI + PI * step / 12.0) * Vector2(half, half * 0.85))
		batch.add_shape(cap, OrganicShape.vertical_gradient(cap, theme.accent, theme.accent.darkened(0.45), top.y - half * 0.8, top.y))
		batch.add(OrganicShape.ellipse(top, Vector2(half, half * 0.16), 0.0, 16), theme.accent.lightened(0.45))
		batch.add(OrganicShape.ellipse(top + Vector2(-half * 0.35, -half * 0.42), Vector2(half * 0.16, half * 0.12), 0.0, 8), theme.accent.lightened(0.6))


static func _add_bellflower(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for side: float in [-1.0, 1.0]:
		var tall: float = rng.randf_range(62.0, 96.0) * size
		var head := Vector2(side * 30.0 * size, -tall + 12.0)
		batch.add_shape(OrganicShape.tapered(Vector2(side * 3.0, 4.0), Vector2(side * 4.0, -tall * 1.15), head, 5.0, 2.5, 8), _fill(18, theme.cover.darkened(0.25)))
		for ring: int in 3:
			batch.add(OrganicShape.ellipse(head + Vector2(0.0, 9.0), Vector2(30.0, 30.0) * size * (1.3 - ring * 0.3), 0.0, 20), Color(theme.accent, 0.08))
		var bell := PackedVector2Array([head + Vector2(-3.0, -2.0), head + Vector2(3.0, -2.0), head + Vector2(9.0, 10.0) * size, head + Vector2(13.0, 21.0) * size,
				head + Vector2(5.0, 17.0) * size, head + Vector2(0.0, 22.0) * size, head + Vector2(-5.0, 17.0) * size, head + Vector2(-13.0, 21.0) * size, head + Vector2(-9.0, 10.0) * size])
		batch.add_shape(bell, OrganicShape.vertical_gradient(bell, theme.accent.darkened(0.25), theme.accent.lightened(0.35), head.y, head.y + 20.0 * size))


static func _add_crystals(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	batch.add(OrganicShape.ellipse(Vector2(0.0, -20.0 * size), Vector2(74.0, 58.0) * size, 0.0, 24), Color(theme.accent, 0.08))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -16.0 * size), Vector2(48.0, 40.0) * size, 0.0, 24), Color(theme.accent, 0.1))
	for index: int in [0, 4, 1, 3, 2]:
		var lean: float = (index - 2) * 0.33
		var way := Vector2(sin(lean), -cos(lean))
		var tall: float = (64.0 - absf(index - 2.0) * 15.0) * size * rng.randf_range(0.8, 1.1)
		var foot := Vector2((index - 2) * 9.0 * size, 5.0)
		var side: Vector2 = way.orthogonal() * 9.0 * size
		var shoulder: Vector2 = foot + way * tall * 0.74
		batch.add(PackedVector2Array([foot + side, shoulder + side, foot + way * tall, foot]), theme.accent.darkened(0.12))
		batch.add(PackedVector2Array([foot, foot + way * tall, shoulder - side, foot - side]), theme.accent.darkened(0.45))
		batch.add_line(foot + way * tall * 0.2, foot + way * tall * 0.94, Color(theme.accent.lightened(0.6), 0.8), 2.0)


static func _add_pine(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(80.0, 128.0) * size
	batch.add_line(Vector2(0.0, 4.0), Vector2(0.0, -tall * 0.5), theme.roots, 8.0)
	for tier: int in 4:
		var low: float = -tall * (0.14 + tier * 0.21)
		var half: float = tall * (0.34 - tier * 0.07)
		batch.add(PackedVector2Array([Vector2(0.0, low - tall * 0.33), Vector2(half, low), Vector2(0.0, low + 7.0), Vector2(-half, low)]), theme.roots.lerp(theme.accent, 0.22 + tier * 0.05))
		batch.add(PackedVector2Array([Vector2(0.0, low - tall * 0.33), Vector2(half * 0.55, low - tall * 0.15), Vector2(half * 0.1, low - tall * 0.12), Vector2(-half * 0.5, low - tall * 0.16)]), theme.cover_highlight)


static func _add_snow_pile(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 3:
		var pile: PackedVector2Array = OrganicShape.ellipse(Vector2((index - 1) * 36.0, 2.0) * size, Vector2(40.0, rng.randf_range(16.0, 32.0)) * size, 0.0, 22)
		batch.add_shape(pile, OrganicShape.vertical_gradient(pile, theme.cover_highlight, theme.cover, -28.0 * size, 4.0))


static func _add_daisies(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 4:
		var head := Vector2((index - 1.5) * 24.0 + rng.randf_range(-6.0, 6.0), -rng.randf_range(26.0, 58.0)) * size
		batch.add_line(Vector2(head.x * 0.7, 4.0), head, theme.cover.darkened(0.15), 3.4)
		batch.add(OrganicShape.ellipse(Vector2(head.x * 0.8 + 7.0, head.y * 0.4), Vector2(9.0, 3.6), -0.5, 10), theme.cover)
		var petals: Color = theme.accent if index % 2 == 0 else Color(1.0, 0.98, 0.95)
		for petal: int in 6:
			batch.add(OrganicShape.ellipse(head + Vector2.from_angle(TAU * petal / 6.0) * 7.0 * size, Vector2(5.4, 5.4) * size, 0.0, 10), petals)
		batch.add(OrganicShape.ellipse(head, Vector2(4.6, 4.6) * size, 0.0, 10), Color("ffd257"))


static func _add_fence(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var wood: Color = theme.stone.lerp(theme.body_top, 0.4)
	for rail: float in [18.0, 38.0]:
		batch.add_line(Vector2(-66.0, -rail) * size, Vector2(66.0, -rail - 2.0) * size, wood.darkened(0.12), 7.0 * size)
	for index: int in 4:
		var x: float = (index - 1.5) * 38.0 * size
		batch.add(PackedVector2Array([Vector2(x - 6.0, 4.0), Vector2(x - 6.0, -48.0 * size), Vector2(x, -56.0 * size), Vector2(x + 6.0, -48.0 * size), Vector2(x + 6.0, 4.0)]), wood)


static func _add_dead_tree(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(80.0, 120.0) * size
	var wood: Color = theme.roots.darkened(0.15)
	batch.add_shape(OrganicShape.tapered(Vector2(0.0, 5.0), Vector2(-9.0, -tall * 0.5), Vector2(6.0, -tall), 19.0 * size, 3.0, 9), _fill(20, wood))
	for index: int in 3:
		var side: float = 1.0 if index % 2 == 0 else -1.0
		var from := Vector2(-3.0, -tall * (0.42 + index * 0.17))
		batch.add_shape(OrganicShape.tapered(from, from + Vector2(side * 17.0, -6.0), from + Vector2(side * 32.0, -29.0) * size, 7.0, 1.5, 6), _fill(14, wood))
		batch.add(OrganicShape.ellipse(from + Vector2(side * 32.0, -30.0) * size, Vector2(4.0, 4.0), 0.0, 8), theme.accent)
	batch.add_polyline(PackedVector2Array([Vector2(-1.0, 0.0), Vector2(-6.0, -tall * 0.25), Vector2(-3.0, -tall * 0.45)]), theme.accent, 3.0)


static func _add_lollipop(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(76.0, 122.0) * size
	var radius: float = 29.0 * size
	var center := Vector2(0.0, -tall)
	batch.add_line(Vector2(0.0, 5.0), center, Color("fff3f6"), 6.5)
	var colors: Array[Color] = [theme.accent, Color("fff3f6")]
	if rng.randf() < 0.5:
		colors[0] = theme.mushroom
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * (radius + 3.5), 0.0, 24), colors[0].darkened(0.35))
	for part: int in 10:
		var wedge := PackedVector2Array([center])
		for step: int in 6:
			# The seams bend, which makes the swirl.
			wedge.append(center + Vector2.from_angle(TAU * (part + step / 5.0) / 10.0) * radius)
		batch.add(wedge, colors[part % 2])
	batch.add(OrganicShape.ellipse(center - Vector2(10.0, 11.0) * size, Vector2(8.0, 5.0) * size, -0.7, 12), Color(1.0, 1.0, 1.0, 0.6))


static func _add_cane(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(60.0, 88.0) * size
	var side: float = 1.0 if rng.randf() < 0.5 else -1.0
	var path := PackedVector2Array([Vector2(0.0, 5.0), Vector2(0.0, -tall)])
	for step: int in range(1, 9):
		var angle: float = PI * step / 8.0
		path.append(Vector2(side * 18.0 * (1.0 - cos(angle)), -tall - sin(angle) * 18.0))
	batch.add_polyline(path, theme.thorn_base.lerp(Color.WHITE, 0.45), 15.0)
	batch.add_polyline(path, Color("fff3f6"), 11.0)
	for stripe: int in 7:
		var y: float = -stripe * tall / 6.5
		batch.add(PackedVector2Array([Vector2(-5.5, y), Vector2(5.5, y - 8.0), Vector2(5.5, y - 14.0), Vector2(-5.5, y - 6.0)]), theme.accent)


static func _add_gear(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	for index: int in 2:
		var radius: float = (38.0 - index * 15.0) * size
		add_gear(batch, Vector2(-14.0 + index * 47.0, -radius * 0.55 - index * 8.0) * size, radius, 9 - index * 2, rng.randf(), theme.accent.darkened(0.3 + index * 0.12), theme.roots)


static func add_gear(batch: PolygonBatch, center: Vector2, radius: float, teeth: int, turn: float, color: Color, hole: Color) -> void:
	for tooth: int in teeth:
		var way := Vector2.from_angle(turn + TAU * tooth / teeth)
		var side: Vector2 = way.orthogonal() * radius * 0.17
		batch.add(PackedVector2Array([center + way * radius * 0.8 + side * 1.35, center + way * radius * 1.2 + side, center + way * radius * 1.2 - side, center + way * radius * 0.8 - side * 1.35]), color)
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius, 0.0, 28), color)
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * 0.78, 0.0, 24), color.darkened(0.22))
	for spoke: int in 3:
		var way: Vector2 = Vector2.from_angle(turn + PI * spoke / 3.0) * radius * 0.78
		batch.add_line(center - way, center + way, color, radius * 0.16)
	batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * 0.26, 0.0, 14), hole)


static func _add_pipe(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var metal: Color = theme.accent.lerp(theme.roots, 0.5)
	for index: int in 2:
		var x: float = (index * 36.0 - 18.0) * size
		var tall: float = rng.randf_range(38.0, 84.0) * size
		batch.add_line(Vector2(x, 5.0), Vector2(x, -tall), metal, 20.0 * size)
		batch.add_line(Vector2(x - 5.0 * size, 5.0), Vector2(x - 5.0 * size, -tall), metal.lightened(0.25), 4.0 * size)
		for ring: float in [0.0, 0.55, 1.0]:
			batch.add_line(Vector2(x - 14.0 * size, -tall * ring), Vector2(x + 14.0 * size, -tall * ring), metal.darkened(0.25), 8.0 * size)


static func _add_lamp(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var tall: float = rng.randf_range(84.0, 116.0) * size
	var bulb := Vector2(0.0, -tall)
	batch.add_line(Vector2(0.0, 5.0), bulb, theme.roots.lightened(0.1), 8.0)
	for ring: int in 4:
		batch.add(OrganicShape.ellipse(bulb, Vector2.ONE * (54.0 - ring * 11.0) * size, 0.0, 22), Color(theme.accent, 0.07))
	batch.add(OrganicShape.ellipse(bulb, Vector2(14.0, 17.0) * size, 0.0, 18), theme.accent.lightened(0.5))
	batch.add_line(bulb + Vector2(-13.0, 16.0) * size, bulb + Vector2(13.0, 16.0) * size, theme.roots.lightened(0.2), 7.0)
	batch.add_line(bulb + Vector2(-10.0, -17.0) * size, bulb + Vector2(10.0, -17.0) * size, theme.roots.lightened(0.2), 6.0)


static func _add_orbit(batch: PolygonBatch, theme: WorldTheme, size: float, rng: RandomNumberGenerator) -> void:
	var center := Vector2(0.0, -rng.randf_range(54.0, 84.0) * size)
	batch.add_shape(OrganicShape.tapered(Vector2(0.0, 5.0), Vector2(7.0, center.y * 0.5), center, 11.0, 4.0, 7), _fill(16, theme.roots.lightened(0.15)))
	var ball: PackedVector2Array = OrganicShape.ellipse(center, Vector2.ONE * 19.0 * size, 0.0, 22)
	batch.add_shape(ball, OrganicShape.vertical_gradient(ball, theme.accent.lightened(0.35), theme.mushroom.darkened(0.3), center.y - 18.0, center.y + 18.0))
	var ring: PackedVector2Array = OrganicShape.ellipse(center, Vector2(35.0, 9.0) * size, -0.3, 26)
	ring.append(ring[0])
	batch.add_polyline(ring, theme.accent.lightened(0.55), 3.4)


static func _fill(count: int, color: Color) -> PackedColorArray:
	var colors := PackedColorArray()
	colors.resize(count)
	colors.fill(color)
	return colors

class_name DecorPainter
extends RefCounted
## Small things that grow and stand on the ground. Each world has its own set. Nothing here affects play, so everything
## is darker or paler than the pieces that do.

enum Kind {
	FOREST, SNOW, MEADOW, CAVE, EMBER, CANDY, CLOCKWORK, COSMIC, DESERT, REEF, BLOSSOM, ROYAL, FAIR, HARBOR, NEON, AUTUMN,
	JUNGLE, TOYS, BAMBOO, HONEY, HAUNTED, PRISM, SAVANNA, LANTERNS, PIXELS, SWAMP, CIRCUS, LIBRARY, STORM, FALLS, POND,
}

const VARIETY: int = 4

## Cells of the sheet with plants.
enum Plant {
	FERN, BUSH, GLOWCAPS, BELLFLOWER, PINE, CRYSTALS, BOULDERS, DAISIES, DEAD_TREE, CACTUS, BIG_LEAVES, REEDS, TOADSTOOL, STUMP, GRASS,
	SAPLING, TULIPS, SUNFLOWER, CORAL, ROUND_CORAL, SEAWEED, SHELL, PALM, BAMBOO,
}

## What stands on the ground: a plant from the sheet, or a function that draws something people made.
static var _things: Dictionary[Kind, Array] = {
	Kind.FOREST: [Plant.FERN, Plant.GLOWCAPS, Plant.BUSH, Plant.FERN],
	Kind.SNOW: [Plant.PINE, Plant.CRYSTALS, Plant.BOULDERS, Plant.PINE],
	Kind.MEADOW: [Plant.BUSH, Plant.DAISIES, _add_fence, Plant.GRASS],
	Kind.CAVE: [Plant.CRYSTALS, Plant.GLOWCAPS, Plant.TOADSTOOL, Plant.FERN],
	Kind.EMBER: [Plant.CRYSTALS, Plant.DEAD_TREE, Plant.BOULDERS, Plant.DEAD_TREE],
	Kind.CANDY: [_add_lollipop, _add_cane, Plant.BUSH, _add_lollipop],
	Kind.CLOCKWORK: [_add_gear, _add_pipe, _add_lamp, _add_gear],
	Kind.COSMIC: [Plant.CRYSTALS, Plant.GLOWCAPS, _add_orbit, Plant.CRYSTALS],
	Kind.DESERT: [Plant.CACTUS, DecorTreasury.add_urn, DecorTreasury.add_bones, Plant.BOULDERS],
	Kind.REEF: [Plant.CORAL, Plant.SEAWEED, Plant.SHELL, Plant.ROUND_CORAL],
	Kind.BLOSSOM: [Plant.SAPLING, DecorTreasury.add_stone_lantern, Plant.BOULDERS, Plant.TULIPS],
	Kind.ROYAL: [DecorTreasury.add_banner, DecorTreasury.add_torch, DecorTreasury.add_topiary, Plant.TULIPS],
	Kind.FAIR: [Plant.TULIPS, DecorTreasury.add_hay, DecorTreasury.add_pinwheel, Plant.DAISIES],
	Kind.HARBOR: [DecorTreasury.add_barrel, Plant.PALM, DecorTreasury.add_anchor, Plant.SHELL],
	Kind.NEON: [DecorTreasury.add_neon_sign, DecorTreasury.add_hydrant, _add_lamp, DecorTreasury.add_neon_sign],
	Kind.AUTUMN: [Plant.BUSH, Plant.TOADSTOOL, DecorTreasury.add_hay, Plant.STUMP],
	Kind.JUNGLE: [Plant.BIG_LEAVES, DecorTreasury.add_idol, Plant.FERN, Plant.BIG_LEAVES],
	Kind.TOYS: [DecorTreasury.add_toy_blocks, DecorTreasury.add_ball, DecorTreasury.add_pinwheel, DecorTreasury.add_drum],
	Kind.BAMBOO: [Plant.BAMBOO, Plant.BOULDERS, DecorTreasury.add_stone_lantern, Plant.FERN],
	Kind.HONEY: [DecorTreasury.add_honey_jar, DecorTreasury.add_comb, Plant.DAISIES, Plant.SUNFLOWER],
	Kind.HAUNTED: [DecorTreasury.add_pumpkin, DecorTreasury.add_gravestone, Plant.DEAD_TREE, DecorTreasury.add_candle],
	Kind.PRISM: [Plant.CRYSTALS, Plant.GLOWCAPS, _add_orbit, Plant.CRYSTALS],
	Kind.SAVANNA: [Plant.GRASS, Plant.STUMP, Plant.BOULDERS, Plant.GRASS],
	Kind.LANTERNS: [DecorTreasury.add_paper_lantern, DecorTreasury.add_stone_lantern, Plant.SAPLING, DecorTreasury.add_paper_lantern],
	Kind.PIXELS: [DecorTreasury.add_pixel_flower, DecorTreasury.add_pixel_bush, DecorTreasury.add_pixel_flower, DecorTreasury.add_pixel_crate],
	Kind.SWAMP: [Plant.REEDS, Plant.TOADSTOOL, Plant.STUMP, Plant.REEDS],
	Kind.CIRCUS: [DecorTreasury.add_ball, DecorTreasury.add_drum, DecorTreasury.add_banner, DecorTreasury.add_pinwheel],
	Kind.LIBRARY: [DecorTreasury.add_book_stack, DecorTreasury.add_candle, DecorTreasury.add_inkpot, DecorTreasury.add_book_stack],
	Kind.STORM: [DecorTreasury.add_coil, Plant.CRYSTALS, Plant.DEAD_TREE, Plant.BOULDERS],
	Kind.FALLS: [Plant.TULIPS, Plant.FERN, Plant.SAPLING, Plant.BELLFLOWER],
	Kind.POND: [Plant.SEAWEED, Plant.BOULDERS, Plant.SEAWEED, Plant.GRASS],
}
## Leaves of worlds whose ground has another colour than their plants.
static var _leaves: Dictionary[Kind, Color] = {
	Kind.DESERT: Color("5b8f56"), Kind.SNOW: Color("3f7268"), Kind.HARBOR: Color("5aa04c"), Kind.REEF: Color("3f9a72"), Kind.POND: Color("6f9a3e"), Kind.BLOSSOM: Color("f29ac0"),
	Kind.EMBER: Color("7a4a3a"), Kind.AUTUMN: Color("d8742c"),
}


## The thing with that number, which is either drawn into [param shapes] or added to [param pictures].
static func add(shapes: PolygonBatch, pictures: SpriteBatch, theme: WorldTheme, choice: int, x: float, size: float, rng: RandomNumberGenerator) -> void:
	var thing: Variant = _things[theme.decor][choice]
	var is_mirrored: bool = rng.randf() < 0.5
	if thing is Callable:
		var painter: Callable = thing
		shapes.transform = Transform2D(0.0, Vector2(-1.0 if is_mirrored else 1.0, 1.0), 0.0, Vector2(x, 0.0))
		painter.call(shapes, theme, size, rng)
	else:
		var plant: int = thing
		var tall: float = (120.0 if plant == Plant.BELLFLOWER else 175.0) * size
		var stiff: bool = plant in [Plant.CRYSTALS, Plant.BOULDERS, Plant.STUMP, Plant.CACTUS, Plant.SHELL, Plant.ROUND_CORAL, Plant.TOADSTOOL]
		pictures.add(plant, Vector2(x, tall * 0.035 + 2.0), tall, is_mirrored, 0.0 if stiff else 0.13, 0.93)


static func create_paint(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({
		&"wood": Color("8a7058").lerp(theme.body_top, 0.45).lightened(0.08), &"leaf": _leaves.get(theme.decor, theme.cover.lerp(theme.cover_highlight, 0.42)),
		&"accent": Color("f4fbff") if theme.decor == Kind.SNOW else theme.accent, &"shade": Color(theme.body_bottom, 0.45), &"glow": 0.0 if theme.decor == Kind.SNOW else 0.25,
	})


static func _add_fence(batch: PolygonBatch, theme: WorldTheme, size: float, _rng: RandomNumberGenerator) -> void:
	var wood: Color = theme.stone.lerp(theme.body_top, 0.4)
	for rail: float in [18.0, 38.0]:
		batch.add_line(Vector2(-66.0, -rail) * size, Vector2(66.0, -rail - 2.0) * size, wood.darkened(0.12), 7.0 * size)
	for index: int in 4:
		var x: float = (index - 1.5) * 38.0 * size
		batch.add(PackedVector2Array([Vector2(x - 6.0, 4.0), Vector2(x - 6.0, -48.0 * size), Vector2(x, -56.0 * size), Vector2(x + 6.0, -48.0 * size), Vector2(x + 6.0, 4.0)]), wood)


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

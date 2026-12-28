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

## Cells of the sheet with things that people made.
enum Prop {
	STONE_LANTERN, GRAVESTONE, IDOL, URNS, BONES, FENCE, BARRELS, HAY, TOY_BLOCKS, BOOKS, BANNER, LOLLIPOP, CANE, HONEY_JAR, HONEYCOMB, CANDLES,
	INKPOT, GEARS, PIPES, LAMP, PLANETS, ANCHOR, NEON_SIGN, HYDRANT, COIL, TORCH, TOPIARY, PUMPKIN, CARVED_PUMPKIN, BALL, PINWHEEL, PAPER_LANTERN, DRUM,
}

## Added to the number of a [enum Prop], so that it is not taken for a [enum Plant].
const PROPS: int = 100
## Props that give light: where, for a prop of size 1, and how far it reaches.
const LIGHTS: Dictionary[Prop, Vector3] = {
	Prop.STONE_LANTERN: Vector3(0.0, -83.0, 62.0), Prop.CANDLES: Vector3(0.0, -84.0, 80.0), Prop.LAMP: Vector3(0.0, -125.0, 90.0), Prop.NEON_SIGN: Vector3(0.0, -109.0, 90.0),
	Prop.COIL: Vector3(0.0, -124.0, 80.0), Prop.TORCH: Vector3(0.0, -122.0, 90.0), Prop.CARVED_PUMPKIN: Vector3(0.0, -36.0, 80.0), Prop.PAPER_LANTERN: Vector3(21.0, -94.0, 80.0),
}
const LIGHT_RINGS: int = 7

## What stands on the ground: a plant, a prop, or a function that draws something made of squares.
static var _things: Dictionary[Kind, Array] = {
	Kind.FOREST: [Plant.FERN, Plant.GLOWCAPS, Plant.BUSH, Plant.FERN],
	Kind.SNOW: [Plant.PINE, Plant.CRYSTALS, Plant.BOULDERS, Plant.PINE],
	Kind.MEADOW: [Plant.BUSH, Plant.DAISIES, PROPS + Prop.FENCE, Plant.GRASS],
	Kind.CAVE: [Plant.CRYSTALS, Plant.GLOWCAPS, Plant.TOADSTOOL, Plant.FERN],
	Kind.EMBER: [Plant.CRYSTALS, Plant.DEAD_TREE, Plant.BOULDERS, Plant.DEAD_TREE],
	Kind.CANDY: [PROPS + Prop.LOLLIPOP, PROPS + Prop.CANE, Plant.BUSH, PROPS + Prop.LOLLIPOP],
	Kind.CLOCKWORK: [PROPS + Prop.GEARS, PROPS + Prop.PIPES, PROPS + Prop.LAMP, PROPS + Prop.GEARS],
	Kind.COSMIC: [Plant.CRYSTALS, Plant.GLOWCAPS, PROPS + Prop.PLANETS, Plant.CRYSTALS],
	Kind.DESERT: [Plant.CACTUS, PROPS + Prop.URNS, PROPS + Prop.BONES, Plant.BOULDERS],
	Kind.REEF: [Plant.CORAL, Plant.SEAWEED, Plant.SHELL, Plant.ROUND_CORAL],
	Kind.BLOSSOM: [Plant.SAPLING, PROPS + Prop.STONE_LANTERN, Plant.BOULDERS, Plant.TULIPS],
	Kind.ROYAL: [PROPS + Prop.BANNER, PROPS + Prop.TORCH, PROPS + Prop.TOPIARY, Plant.TULIPS],
	Kind.FAIR: [Plant.TULIPS, PROPS + Prop.HAY, PROPS + Prop.PINWHEEL, Plant.DAISIES],
	Kind.HARBOR: [PROPS + Prop.BARRELS, Plant.PALM, PROPS + Prop.ANCHOR, Plant.SHELL],
	Kind.NEON: [PROPS + Prop.NEON_SIGN, PROPS + Prop.HYDRANT, PROPS + Prop.LAMP, PROPS + Prop.NEON_SIGN],
	Kind.AUTUMN: [Plant.BUSH, Plant.TOADSTOOL, PROPS + Prop.HAY, Plant.STUMP],
	Kind.JUNGLE: [Plant.BIG_LEAVES, PROPS + Prop.IDOL, Plant.FERN, Plant.BIG_LEAVES],
	Kind.TOYS: [PROPS + Prop.TOY_BLOCKS, PROPS + Prop.BALL, PROPS + Prop.PINWHEEL, PROPS + Prop.DRUM],
	Kind.BAMBOO: [Plant.BAMBOO, Plant.BOULDERS, PROPS + Prop.STONE_LANTERN, Plant.FERN],
	Kind.HONEY: [PROPS + Prop.HONEY_JAR, PROPS + Prop.HONEYCOMB, Plant.DAISIES, Plant.SUNFLOWER],
	Kind.HAUNTED: [PROPS + Prop.CARVED_PUMPKIN, PROPS + Prop.GRAVESTONE, Plant.DEAD_TREE, PROPS + Prop.CANDLES],
	Kind.PRISM: [Plant.CRYSTALS, Plant.GLOWCAPS, PROPS + Prop.PLANETS, Plant.CRYSTALS],
	Kind.SAVANNA: [Plant.GRASS, Plant.STUMP, Plant.BOULDERS, Plant.GRASS],
	Kind.LANTERNS: [PROPS + Prop.PAPER_LANTERN, PROPS + Prop.STONE_LANTERN, Plant.SAPLING, PROPS + Prop.PAPER_LANTERN],
	Kind.PIXELS: [DecorTreasury.add_pixel_flower, DecorTreasury.add_pixel_bush, DecorTreasury.add_pixel_flower, DecorTreasury.add_pixel_crate],
	Kind.SWAMP: [Plant.REEDS, Plant.TOADSTOOL, Plant.STUMP, Plant.REEDS],
	Kind.CIRCUS: [PROPS + Prop.BALL, PROPS + Prop.DRUM, PROPS + Prop.BANNER, PROPS + Prop.PINWHEEL],
	Kind.LIBRARY: [PROPS + Prop.BOOKS, PROPS + Prop.CANDLES, PROPS + Prop.INKPOT, PROPS + Prop.BOOKS],
	Kind.STORM: [PROPS + Prop.COIL, Plant.CRYSTALS, Plant.DEAD_TREE, Plant.BOULDERS],
	Kind.FALLS: [Plant.TULIPS, Plant.FERN, Plant.SAPLING, Plant.BELLFLOWER],
	Kind.POND: [Plant.SEAWEED, Plant.BOULDERS, Plant.SEAWEED, Plant.GRASS],
}
## Leaves of worlds whose ground has another colour than their plants.
static var _leaves: Dictionary[Kind, Color] = {
	Kind.DESERT: Color("5b8f56"), Kind.SNOW: Color("3f7268"), Kind.HARBOR: Color("5aa04c"), Kind.REEF: Color("3f9a72"), Kind.POND: Color("6f9a3e"), Kind.BLOSSOM: Color("f29ac0"),
	Kind.EMBER: Color("7a4a3a"), Kind.AUTUMN: Color("d8742c"),
}


## The thing with that number, which is drawn into [param shapes] or added to one of the two sheets.
static func add(shapes: PolygonBatch, plants: SpriteBatch, props: SpriteBatch, theme: WorldTheme, choice: int, x: float, size: float, rng: RandomNumberGenerator) -> void:
	var thing: Variant = _things[theme.decor][choice]
	var is_mirrored: bool = rng.randf() < 0.5
	if thing is Callable:
		var painter: Callable = thing
		shapes.transform = Transform2D(0.0, Vector2(-1.0 if is_mirrored else 1.0, 1.0), 0.0, Vector2(x, 0.0))
		painter.call(shapes, theme, size, rng)
		return
	var cell: int = thing
	if cell >= PROPS:
		var prop: int = cell - PROPS
		props.add(prop, Vector2(x, 9.0 * size + 1.0), 175.0 * size, is_mirrored)
		if LIGHTS.has(prop as Prop):
			_add_light(shapes, LIGHTS[prop as Prop] * size, x, is_mirrored, theme.accent)
		return
	var tall: float = (120.0 if cell == Plant.BELLFLOWER else 175.0) * size
	var stiff: bool = cell in [Plant.CRYSTALS, Plant.BOULDERS, Plant.STUMP, Plant.CACTUS, Plant.SHELL, Plant.ROUND_CORAL, Plant.TOADSTOOL]
	plants.add(cell, Vector2(x, tall * 0.035 + 2.0), tall, is_mirrored, 0.0 if stiff else 0.13, 0.93)


static func _add_light(shapes: PolygonBatch, light: Vector3, x: float, is_mirrored: bool, tint: Color) -> void:
	shapes.transform = Transform2D.IDENTITY
	var center := Vector2(x + (-light.x if is_mirrored else light.x), light.y)
	for ring: int in LIGHT_RINGS:
		shapes.add(OrganicShape.ellipse(center, Vector2.ONE * light.z * (1.0 - float(ring) / LIGHT_RINGS), 0.0, 20), Color(tint, 0.045))


static func create_paint(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({
		&"wood": Color("8a7058").lerp(theme.body_top, 0.45).lightened(0.08), &"leaf": _leaves.get(theme.decor, theme.cover.lerp(theme.cover_highlight, 0.42)),
		&"accent": Color("f4fbff") if theme.decor == Kind.SNOW else theme.accent, &"shade": Color(theme.body_bottom, 0.45), &"glow": 0.0 if theme.decor == Kind.SNOW else 0.25,
	})


## Things that people made keep their own colours. Only a little of the light of the world falls on them.
static func create_prop_paint(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({&"is_natural": true, &"cast": Color.WHITE.lerp(theme.cover_highlight.lerp(theme.body_top, 0.5), 0.34 if theme.is_bright else 0.48)})

class_name LevelFixtures
extends RefCounted
## Small levels for tests.

const FLOOR: int = 13


## A flat level with solid ground, starting at column 3 and ending three columns before the right end.
static func flat(columns: int = 32) -> LevelDefinition:
	var level := LevelDefinition.new()
	level.columns = columns
	level.spawn = Vector2i(3, FLOOR)
	level.exit = Vector2i(columns - 4, FLOOR)
	level.platforms = [platform(&"ground", Rect2i(0, 14, columns, 4))]
	return level


static func platform(id: StringName, cells: Rect2i) -> PlatformSpec:
	var spec := PlatformSpec.new()
	spec.id = id
	spec.cells = cells
	return spec


static func motion() -> PlayerMotionConfig:
	return load("res://resources/player/default_motion.tres")

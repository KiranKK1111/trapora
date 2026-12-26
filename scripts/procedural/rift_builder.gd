class_name RiftBuilder
extends RefCounted
## Lays out the worlds behind the rifts. Each has one danger that is found nowhere else, and one way out.

enum Kind { HOLLOW, FURNACE, GRINDER, THRONE, FOREST, SUNKEN }

const TOTAL: int = 6
## The order in which levels take turns through them.
const ORDER: Array[Kind] = [Kind.FOREST, Kind.SUNKEN, Kind.HOLLOW, Kind.FURNACE, Kind.GRINDER, Kind.THRONE]
const LENGTH: int = 104
const TIDE_LENGTH: int = 84
## Wide enough to fill the widest phone screens.
const ARENA_COLUMNS: int = 38
const START: int = 8
## The forest wakes up here, and in the sunken world the hunt begins.
const FOREST_LENGTH: int = 112
const FOREST_WAKES: int = 58
const SUNKEN_LENGTH: int = 92
const SUNKEN_WAKES: int = 24
## The rock above the sunken world reaches down to this row.
const SUNKEN_CEILING: int = 4

@warning_ignore_start("integer_division")

static func build(kind: Kind, random: SeededRandom, difficulty: int) -> LevelDefinition:
	var level: LevelDefinition
	match kind:
		Kind.FURNACE:
			level = _build_furnace(random, difficulty)
		Kind.THRONE:
			level = build_arena(PieceTypes.BOSS, difficulty)
		Kind.FOREST:
			level = _build_forest(random, difficulty)
		Kind.SUNKEN:
			level = _build_sunken(random, difficulty)
		_:
			level = _build_chase(kind, random, difficulty)
	level.id = StringName("rift_%d" % kind)
	level.rift_kind = kind
	return level


## Something enormous comes from behind. There is no time to look around.
static func _build_chase(kind: Kind, random: SeededRandom, difficulty: int) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(START + 2)
	var ways: Array[Passage] = [GapsPassage.new(), ThornBedsPassage.new(), HillsPassage.new(), IslandsPassage.new()]
	var last: int = -1
	while to.column < LENGTH:
		var next: int = random.between(0, ways.size() - 1)
		if next == last:
			next = (next + 1) % ways.size()
		last = next
		ways[next].build(to, random, difficulty / 2)
		to.ground(3)
		if kind == Kind.GRINDER and random.chance(60):
			_add_small_wheel(to, random)
		elif random.chance(45):
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEVER, 0)
			to.ground(3)
	to.climb(-Playfield.ROWS)
	var speed: int = 300 + difficulty * 3 / 10
	var level: LevelDefinition = _close(to)
	level.pieces.append(PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, Playfield.ROWS), Vector2i(level.columns - 1, 0), speed, 0,
			DoomModel.WHEEL if kind == Kind.GRINDER else DoomModel.MAW, 330))
	return level


static func _add_small_wheel(to: LapBuilder, random: SeededRandom) -> void:
	var length: int = 15
	to.piece(PieceTypes.WHEEL, Rect2i(to.column, to.row - 1, length, 1), Vector2i(-1, 0), 0, 0, WheelModel.HOP if random.chance(50) else &"", 30)
	to.ground(length)


## Low ground that burns whenever the tide comes, and perches to wait on.
static func _build_furnace(random: SeededRandom, difficulty: int) -> LevelDefinition:
	var to := LapBuilder.new()
	to.climb(2)
	to.ground(START)
	while to.column < TIDE_LENGTH:
		to.climb(-2)
		var width: int = random.between(6, 8)
		to.glimmer_line(to.column + 1, to.row - 1, width - 2)
		if random.chance(35 + difficulty / 3):
			to.thorns(to.column + width / 2, 1)
			to.ground(width)
		elif random.chance(50):
			to.ground(2)
			to.gap(random.between(2, 3))
			to.ground(3)
		else:
			to.ground(width)
		to.climb(2)
		if random.chance(25 + difficulty / 4):
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.STEP, 0)
		to.ground(random.between(2, 3))
	to.ground(3)
	to.climb(-2)
	var level: LevelDefinition = _close(to)
	level.spawn.y = Playfield.FLOOR_ROW - 3
	level.pieces.append(PieceSpec.create(PieceTypes.TIDE, Rect2i(0, 0, 1, Playfield.ROWS), Vector2i(level.columns - 1, 0), 62 - difficulty / 8))
	return level


## Trees that fall, swing and bite. Halfway through, the oldest of them has had enough and comes along.
static func _build_forest(random: SeededRandom, difficulty: int) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(START + 2)
	var ways: Array[Passage] = [TimberPassage.new(), SwingingLogsPassage.new(), AmbushPassage.new(), PodAlleyPassage.new()]
	var last: int = -1
	while to.column < FOREST_LENGTH:
		# Nobody has time for a falling bridge with an oak behind them.
		var next: int = random.between(0 if to.column < FOREST_WAKES - 12 else 1, ways.size() - 1)
		if next == last:
			next = next % (ways.size() - 1) + 1
		last = next
		ways[next].build(to, random, difficulty * 2 / 3)
		to.ground(2)
		if random.chance(55):
			# Leaves on the ground, with nothing below.
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEVER, 0)
		to.ground(3)
		to.climb(random.between(-2, 2))
	to.climb(-Playfield.ROWS)
	var level: LevelDefinition = _close(to)
	level.pieces.append(PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, Playfield.ROWS), Vector2i(level.columns - 1, 0), 270 + difficulty * 3 / 10, 0,
			DoomModel.OAK, FOREST_WAKES * Playfield.CELL))
	return level


## A flooded cave. Something with a light on its head lives there.
static func _build_sunken(random: SeededRandom, difficulty: int) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(START + 2)
	var sea := SeaBuilder.new(to, random, difficulty * 2 / 3, SUNKEN_CEILING, SUNKEN_CEILING)
	while to.column < SUNKEN_LENGTH:
		sea.add_section()
	var level: LevelDefinition = _close(to)
	level.platforms.append(_create_block(&"ceiling", Rect2i(0, 0, level.columns, SUNKEN_CEILING)))
	level.waters.append(Rect2i(0, 0, level.columns, Playfield.ROWS))
	level.pieces.append(PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, Playfield.ROWS), Vector2i(level.columns - 1, 0), 175 + difficulty * 3 / 10, 0,
			DoomModel.ANGLER, SUNKEN_WAKES * Playfield.CELL))
	return level


## Flat ground, a little help, and somebody who has been waiting. The pace is in percent.
static func build_arena(ruler: StringName, difficulty: int, haste: int = 0) -> LevelDefinition:
	var level := LevelDefinition.new()
	level.is_arena = true
	level.columns = ARENA_COLUMNS
	level.spawn = Vector2i(10, Playfield.FLOOR_ROW - 1)
	level.exit = Vector2i(ARENA_COLUMNS - 3, Playfield.FLOOR_ROW - 1)
	level.platforms.append(_create_block(&"floor", Rect2i(0, Playfield.FLOOR_ROW, ARENA_COLUMNS, Playfield.ROWS - Playfield.FLOOR_ROW)))
	# Whoever comes here weak gets a little help.
	level.pieces.append(PieceSpec.create(PieceTypes.FOOD, Rect2i(5, Playfield.FLOOR_ROW - 1, 1, 1), Vector2i.ZERO, 0, 0, PlayerPerks.POWER_FOODS[0]))
	level.pieces.append(PieceSpec.create(ruler, Rect2i(2, Playfield.FLOOR_ROW - 1, ARENA_COLUMNS - 4, 1), Vector2i.ZERO, 95 + difficulty / 4 + haste, 0, &"", 330))
	return level


static func _close(to: LapBuilder) -> LevelDefinition:
	to.ground(LevelGenerator.SAFE_END + 3)
	var level: LevelDefinition = to.finish()
	level.spawn = Vector2i(3, Playfield.FLOOR_ROW - 1)
	level.exit = Vector2i(level.columns - 3, Playfield.FLOOR_ROW - 1)
	return level


static func _create_block(id: StringName, cells: Rect2i) -> PlatformSpec:
	var block := PlatformSpec.new()
	block.id = id
	block.cells = cells
	return block

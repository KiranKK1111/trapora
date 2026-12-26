class_name SpecialMission
extends RefCounted
## Every fifth level breaks the pattern: one idea fills all of it. At every twenty-fifth, a ruler waits behind the exit.

enum Kind { NONE, DARK, CHASE, FLOOD, QUAKE, ECHO, PARADE, RULER }

const EVERY: int = 5
const RULER_EVERY: int = 25
## The order in which they take turns between two rulers.
const ORDER: Array[Kind] = [Kind.DARK, Kind.CHASE, Kind.FLOOD, Kind.QUAKE, Kind.ECHO, Kind.PARADE]
const TITLES: Dictionary[Kind, String] = {
	Kind.DARK: "Lights Out", Kind.CHASE: "The Great Escape", Kind.FLOOD: "The Rising Fire", Kind.QUAKE: "Nothing Holds",
	Kind.ECHO: "Your Own Shadow", Kind.PARADE: "Everybody Is Here", Kind.RULER: "The Last Door",
}
const COMMANDS: Dictionary[Kind, String] = {
	Kind.DARK: "Stay in the light!", Kind.CHASE: "It never stops. Run!", Kind.FLOOD: "Be high when the fire comes!",
	Kind.QUAKE: "Do not trust the ground!", Kind.ECHO: "Do not stand still!", Kind.PARADE: "Watch every step!",
	Kind.RULER: "Somebody waits at the end!",
}
const LENGTH: int = 88
## Columns before something huge wakes up.
const CHASE_START: int = 14
const CHASE_WAKES: int = 780
const ECHO_LENGTH: int = 36
## Tricks with ground that cannot be trusted, and tricks with somebody in them.
const SHAKY: PackedStringArray = ["TrustIssuesPassage", "SlipperyIslandsPassage", "VanishingBridgePassage", "DominoFloorPassage", "LandingGonePassage",
	"KindPitPassage", "RisingStepsPassage", "SpringFloorPassage", "ShrinkingGroundPassage", "FlyingStepsPassage", "SlidingStairsPassage",
	"MovingDayPassage", "FallingSkyPassage", "GlimmerBaitPassage"]
const CROWDED: PackedStringArray = ["HoppersPassage", "MothsPassage", "SpittersPassage", "WheelChasePassage", "WheelFrontPassage", "BoulderRunPassage",
	"MagicianPassage", "SneezePassage", "StormCloudPassage", "CrossfirePassage", "GiantPassage", "GloveDoorPassage", "GlovePongPassage"]

@warning_ignore_start("integer_division")

static func of(number: int) -> Kind:
	if number % RULER_EVERY == 0:
		return Kind.RULER
	if number % EVERY != 0:
		return Kind.NONE
	return ORDER[(number / EVERY - number / RULER_EVERY - 1) % ORDER.size()]


## Whether a level is played with the tricks of the [TrickBook]. The others bring their own.
static func uses_book(number: int) -> bool:
	return of(number) in [Kind.NONE, Kind.DARK, Kind.RULER]


## Whether a whole lap is laid out by this class.
static func is_layout(kind: Kind) -> bool:
	return kind == Kind.CHASE or kind == Kind.FLOOD


## The row of the ground where laps begin and end. The fire must not reach it.
static func get_ground_row(kind: Kind) -> int:
	return Playfield.FLOOR_ROW - 2 if kind == Kind.FLOOD else Playfield.FLOOR_ROW


static func get_rift_count(kind: Kind) -> int:
	return 0 if is_layout(kind) else 1


## The second time around, some of them happen in the dark.
static func get_mood(number: int) -> LevelDefinition.Mood:
	match of(number):
		Kind.DARK:
			return LevelDefinition.Mood.DARK
		Kind.QUAKE:
			return LevelDefinition.Mood.QUAKE
		Kind.CHASE, Kind.ECHO, Kind.PARADE:
			return LevelDefinition.Mood.NIGHT if number > RULER_EVERY * 2 else LevelDefinition.Mood.DAY
	return LevelDefinition.Mood.DAY


## The tricks of a level with an idea of its own, in a new order every time.
static func create_tricks(kind: Kind, passages: Array[Passage], random: SeededRandom, difficulty: int) -> Array[Passage]:
	var names: PackedStringArray = SHAKY if kind == Kind.QUAKE else CROWDED
	var tricks: Array[Passage] = []
	for passage: Passage in passages:
		if kind == Kind.ECHO:
			if passage.kind == Passage.TRICK and DuoPassage.is_possible(passage, DuoPassage.Air.ECHO):
				tricks.append(DuoPassage.new(passage, DuoPassage.Air.ECHO))
		elif names.has(String(passage.get_id())):
			tricks.append(GrownPassage.new(passage) if random.chance(difficulty) else passage)
	return random_order(tricks, random)


static func random_order(passages: Array[Passage], random: SeededRandom) -> Array[Passage]:
	var left: Array[Passage] = passages.duplicate()
	var mixed: Array[Passage] = []
	while not left.is_empty():
		mixed.append(left.pop_at(random.between(0, left.size() - 1)))
	return mixed


## Fills a lap from the cursor on.
static func lay_out(kind: Kind, to: LapBuilder, lap: int, random: SeededRandom, difficulty: int) -> void:
	if kind == Kind.CHASE:
		_lay_out_chase(to, lap, random, difficulty)
	else:
		_lay_out_flood(to, random, difficulty)


## Something enormous comes from behind, in every lap somebody else.
static func _lay_out_chase(to: LapBuilder, lap: int, random: SeededRandom, difficulty: int) -> void:
	to.ground(CHASE_START)
	var ways: Array[Passage] = [GapsPassage.new(), ThornBedsPassage.new(), HillsPassage.new(), IslandsPassage.new(), LowCavePassage.new()]
	var last: int = -1
	while to.column < LENGTH:
		var next: int = random.between(0, ways.size() - 1)
		if next == last:
			next = (next + 1) % ways.size()
		last = next
		ways[next].build(to, random, difficulty / 2)
		to.ground(3)
		match random.between(0, 3):
			0:
				to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEVER, 0)
				to.ground(3)
			1:
				to.glimmer_line(to.column, to.row - 1, 5)
				to.belt(6, 1, 12)
				to.ground(2)
			2:
				to.round = PieceSpec.Round.AGAIN
				to.piece(PieceTypes.AMBUSHER, Rect2i(to.column + 1, to.row - 1, 1, 1))
				to.round = PieceSpec.Round.ALWAYS
				to.ground(4)
	to.climb(-Playfield.ROWS)
	to.ground(8)
	var variant: StringName = [DoomModel.WHEEL, DoomModel.MAW, DoomModel.OAK][lap % 3]
	to.piece(PieceTypes.DOOM, Rect2i(5, 0, 1, Playfield.ROWS), Vector2i(to.column - 6, 0), 290 + difficulty * 3 / 10, 0, variant, CHASE_WAKES)


## Low ground that burns whenever the fire comes, and perches to wait on.
static func _lay_out_flood(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	while to.column < LENGTH:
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
		if random.chance(25):
			# Some of the low ground has a perch above it.
			to.ground(2)
			to.ledge(to.column + 1, to.row - 2, 3)
			to.ground(4)
		to.ground(random.between(2, 3))
	to.ground(3)


static func create_tide(columns: int, difficulty: int) -> PieceSpec:
	return PieceSpec.create(PieceTypes.TIDE, Rect2i(0, Playfield.ROWS - 2, 1, 2), Vector2i(columns - 1, 0), 66 - difficulty / 8)


## A shadow that follows for a while, then another one.
static func add_echoes(lap: LevelDefinition) -> void:
	var from: int = 12
	while from + ECHO_LENGTH < lap.columns - 8:
		var is_covered: bool = lap.pieces.any(func(piece: PieceSpec) -> bool:
			return piece.type == PieceTypes.ECHO and piece.cells.intersects(Rect2i(from, 0, ECHO_LENGTH, 1)))
		if not is_covered:
			lap.pieces.append(PieceSpec.create(PieceTypes.ECHO, Rect2i(from, 0, ECHO_LENGTH, Playfield.FLOOR_ROW)))
		from += ECHO_LENGTH + 4

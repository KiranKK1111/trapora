class_name LevelGenerator
extends LevelSource
## Creates endless levels. The same run seed and level number always describe the same level.
##
## Every lap is played by the route finder before it is accepted. A lap that cannot be finished is replaced.

@warning_ignore_start("integer_division")
## Raise this whenever the same seed would give a different level than before.
const VERSION: int = 2
const LAP_ATTEMPTS: int = 6
const MIN_LAPS: int = 5
const MAX_LAPS: int = 7
const SAFE_START: int = 7
const SAFE_END: int = 6
## The real exit runs away in some levels. Columns it covers, and how close the player gets.
const CHASE_COLUMNS: int = 21
const CHASE_JUMPS: int = 3
const CHASE_REACH: int = 170
## Difficulty added at each position of a five-level cycle: introduce, practise, combine, challenge, recover.
const RHYTHM: Array[int] = [0, 6, 12, 20, -4]
const FIRST_WORDS: PackedStringArray = ["Whispering", "Crooked", "Sleepless", "Hollow", "Drifting", "Forgotten", "Tangled",
	"Silver", "Restless", "Hidden", "Wandering", "Quiet", "Broken", "Golden", "Curious", "Midnight"]
const SECOND_WORDS: PackedStringArray = ["Path", "Garden", "Steps", "Crossing", "Hills", "Lanterns", "Roots", "Bridge",
	"Echo", "Bend", "Promise", "Shortcut", "Secret", "Detour", "Riddle", "Welcome"]

var _run_seed: int
var _finder: RouteFinder
var _structure := LevelStructureValidator.new()
var _passages: Array[Passage] = PassageCatalog.create_all()


func _init(run_seed: int, config: PlayerMotionConfig) -> void:
	_run_seed = run_seed
	_finder = RouteFinder.new(config)


func get_level(number: int) -> LevelDefinition:
	return generate(number).level


func generate(number: int) -> GenerationReport:
	var level_seed: int = SeededRandom.combine(SeededRandom.combine(_run_seed, VERSION), number)
	var random := SeededRandom.new(level_seed)
	var report := GenerationReport.new()
	report.difficulty = get_difficulty(number)
	var level := LevelDefinition.new()
	level.id = StringName("%d-%d" % [_run_seed, number])
	level.title = "%s %s" % [FIRST_WORDS[random.between(0, FIRST_WORDS.size() - 1)], SECOND_WORDS[random.between(0, SECOND_WORDS.size() - 1)]]
	level.columns = 0
	report.level = level
	var recent: Array[StringName] = []
	var deck := SurpriseDeck.new(_passages.filter(func(passage: Passage) -> bool:
		return passage.kind == Passage.TRICK and passage.first_level <= number))
	var laps: int = mini(MIN_LAPS + number / 3, MAX_LAPS)
	for lap: int in laps:
		_append(level, _create_lap(number, SeededRandom.combine(level_seed, lap + 1), report, recent, deck), lap)
	if number % 3 == 2 or random.chance(20):
		_add_chase(level)
	return report


## From 0 to 100. Rises quickly at first, then ever more slowly, and moves in waves.
static func get_difficulty(number: int) -> int:
	var base: int = 80 * (number - 1) / (number + 11)
	return clampi(base + RHYTHM[(number - 1) % RHYTHM.size()], 0, 100)


func _create_lap(number: int, lap_seed: int, report: GenerationReport, recent: Array[StringName],
		deck: SurpriseDeck) -> LevelDefinition:
	for attempt: int in LAP_ATTEMPTS:
		var random := SeededRandom.new(SeededRandom.combine(lap_seed, attempt))
		var kinds: Array[StringName] = recent.duplicate()
		var hand: SurpriseDeck = deck.copy()
		var lap: LevelDefinition = _lay_out(number, random, report.difficulty, kinds, hand)
		if _accept(lap, report):
			recent.assign(kinds)
			deck.take_from(hand)
			return lap
		report.rejected_laps += 1
	report.fallback_laps += 1
	var simple: LevelDefinition = _lay_out_simple(SeededRandom.new(lap_seed))
	_accept(simple, report)
	return simple


func _accept(lap: LevelDefinition, report: GenerationReport) -> bool:
	var issues: Array[LevelIssue] = _structure.check(lap)
	if not issues.is_empty():
		report.problems.append("structure: %s" % issues[0])
		return false
	var route: Route = _finder.find(lap)
	report.expansions += route.expansions
	if not route.is_found:
		report.problems.append("no route past column %d" % int(route.farthest_x / Playfield.CELL))
		return false
	report.route_seconds += route.get_seconds()
	return true


func _lay_out(number: int, random: SeededRandom, difficulty: int, recent: Array[StringName],
		deck: SurpriseDeck) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(SAFE_START)
	var length: int = random.between(84, 100)
	var until_trick: int = random.between(0, 1)
	while to.column < length:
		var passage: Passage
		if until_trick == 0:
			passage = deck.draw(random)
			# The pause between two tricks varies, so that there is no rhythm to learn.
			until_trick = random.between(0, 2)
		else:
			until_trick -= 1
			passage = _choose(number, random, recent)
			recent.append(passage.kind)
			if recent.size() > 2:
				recent.pop_front()
		passage.build(to, random, difficulty)
		to.ground(random.between(1, 2))
		to.climb(random.between(-2, 2))
		to.ground(random.between(2, 3))
	return _close(to)


## A gentle lap that is always possible.
func _lay_out_simple(random: SeededRandom) -> LevelDefinition:
	var to := LapBuilder.new()
	to.ground(SAFE_START)
	while to.column < 84:
		GapsPassage.new().build(to, random, 0)
		RestPassage.new().build(to, random, 0)
	return _close(to)


func _close(to: LapBuilder) -> LevelDefinition:
	to.climb(-Playfield.ROWS)
	to.ground(SAFE_END)
	var lap: LevelDefinition = to.finish()
	lap.spawn = Vector2i(2, Playfield.FLOOR_ROW - 1)
	lap.exit = Vector2i(lap.columns - 3, Playfield.FLOOR_ROW - 1)
	return lap


func _choose(number: int, random: SeededRandom, recent: Array[StringName]) -> Passage:
	var total: int = 0
	var open: Array[Passage] = []
	for passage: Passage in _passages:
		if passage.kind != Passage.TRICK and passage.first_level <= number and not recent.has(passage.kind):
			open.append(passage)
			total += passage.weight
	var pick: int = random.between(1, total)
	for passage: Passage in open:
		pick -= passage.weight
		if pick <= 0:
			return passage
	return open.back()


## Adds free ground behind the last lap, where the exit jumps away a few times.
func _add_chase(level: LevelDefinition) -> void:
	var ground := PlatformSpec.new()
	ground.id = &"chase"
	ground.cells = Rect2i(level.columns, Playfield.FLOOR_ROW, CHASE_COLUMNS, Playfield.ROWS - Playfield.FLOOR_ROW)
	level.platforms.append(ground)
	level.pieces.append(PieceSpec.create(PieceTypes.RUNAWAY_DOOR, level.get_exit_cells(), Vector2i(CHASE_COLUMNS, 0),
			CHASE_JUMPS, 0, &"", CHASE_REACH))
	level.exit.x += CHASE_COLUMNS
	level.columns += CHASE_COLUMNS


## Adds a lap at the right end of the level.
func _append(level: LevelDefinition, lap: LevelDefinition, number: int) -> void:
	var offset := Vector2i(level.columns, 0)
	if number == 0:
		level.spawn = lap.spawn
	else:
		level.checkpoints.append(lap.spawn + offset)
	for platform: PlatformSpec in lap.platforms:
		platform.id = StringName("lap_%d_%s" % [number + 1, platform.id])
		platform.cells.position += offset
		level.platforms.append(platform)
	for cells: Rect2i in lap.spikes:
		level.spikes.append(Rect2i(cells.position + offset, cells.size))
	for piece: PieceSpec in lap.pieces:
		piece.cells.position += offset
		level.pieces.append(piece)
	for cell: Vector2i in lap.glimmers:
		level.glimmers.append(cell + offset)
	level.exit = lap.exit + offset
	level.columns += lap.columns

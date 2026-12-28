class_name LevelGenerator
extends LevelSource
## Creates endless levels. The same run seed and level number always describe the same level.
##
## Every lap is played by the route finder before it is accepted. A lap that cannot be finished is replaced. All of them are
## played at the same time, because that is most of the work.

@warning_ignore_start("integer_division")
## Raise this whenever the same seed would give a different level than before.
const VERSION: int = 10
## More threads than this get in the way of each other. While somebody plays, most of the processor belongs to the picture.
const URGENT_THREADS: int = 4
const QUIET_THREADS: int = 2
const LAP_ATTEMPTS: int = 6
const RIFT_ATTEMPTS: int = 5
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
## Every level leads to this many other worlds, except the very first one, which leads to one.
const RIFTS: int = 2
## How much water a level has: none, a lake in some laps, or a sea in every lap.
enum Water { DRY, LAKES, SEA }
const LAKE_CHANCE: int = 45
## The place of a sea in the list of extras.
const SEA_EXTRA := &"sea"
const CLOCK_CHANCE: int = 60
## The trick that belongs to the world, and dangers that come with the night or with a storm.
const WORLD_EXTRA := &"world"
const WEATHER_EXTRA := &"weather"
const WORLDS: int = 30
## Who waits behind the exit of every twenty-fifth level.
const RULERS: Array[StringName] = [PieceTypes.OWL, PieceTypes.KETTLE, PieceTypes.BOSS, PieceTypes.JESTER]
const RULER_TITLES: PackedStringArray = ["The Midnight Owl", "Old Clank", "The Grand Grump", "The Trickster"]
const RULER_COMMANDS: PackedStringArray = ["Wait until the beak is stuck!", "Wait until the lid pops open!", "Wait until he is dizzy!", "Only one of them is real!"]
const STAR := PlayerPerks.STAR
const POWER_FOODS: Array[StringName] = PlayerPerks.POWER_FOODS
const FIRST_WORDS: PackedStringArray = ["Whispering", "Crooked", "Sleepless", "Hollow", "Drifting", "Forgotten", "Tangled",
	"Silver", "Restless", "Hidden", "Wandering", "Quiet", "Broken", "Golden", "Curious", "Midnight"]
const SECOND_WORDS: PackedStringArray = ["Path", "Garden", "Steps", "Crossing", "Hills", "Lanterns", "Roots", "Bridge",
	"Echo", "Bend", "Promise", "Shortcut", "Secret", "Detour", "Riddle", "Welcome"]

## What a lap has to contain besides its passages.
class LapPlan:
	extends RefCounted
	var number: int
	var lap: int
	## Every level has one star rush, never in the first or the last lap.
	var star_lap: int
	var last_lap: int
	var ending: LevelEnding.Kind
	## The laps with a hole that leads to another world.
	var rift_laps: Array[int]
	## The lap with the clock that turns back time, or -1.
	var clock_lap: int
	var special: SpecialMission.Kind
	var mood: LevelDefinition.Mood
	## The laps with the trick of the world, and those with bad weather.
	var world_laps: Array[int]
	var weather_laps: Array[int]
	## How often this player has been in the world before.
	var tour: int

## A lap, what it left for the next one to choose from, and what became of playing it.
class LapDraft:
	extends RefCounted
	var lap: LevelDefinition
	var recent: Array[StringName]
	var deck: SurpriseDeck
	var attempt: int
	var trial: LapTrial

var _run_seed: int
var _config: PlayerMotionConfig
## The water in each of the worlds that levels take turns through.
var _waters: Array[Water]
var _passages: Array[Passage] = PassageCatalog.create_all()
var _book: TrickBook


func _init(run_seed: int, config: PlayerMotionConfig, waters: Array[Water] = [Water.LAKES]) -> void:
	_run_seed = run_seed
	_waters = waters
	_config = config
	_book = TrickBook.new(run_seed, _passages.filter(func(passage: Passage) -> bool: return passage.kind == Passage.TRICK))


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
	if number % SpecialMission.EVERY == 1:
		var before: int = _book.get_kind_count(number - 1) if number > 1 else 0
		level.new_tricks = _book.get_kind_count(number + SpecialMission.EVERY - 1) - before
	var plan := LapPlan.new()
	plan.number = number
	plan.special = SpecialMission.of(number)
	# Bad weather takes its time too, so there is less of everything else.
	var most: int = MAX_LAPS if number <= WORLDS else MAX_LAPS - 1
	var laps: int = mini(MIN_LAPS + number / 3, most) if plan.special == SpecialMission.Kind.NONE else MIN_LAPS
	var deck := SurpriseDeck.new(_book.deal(number) if SpecialMission.uses_book(number)
			else SpecialMission.create_tricks(plan.special, _passages, SeededRandom.new(SeededRandom.combine(level_seed, 2000)), report.difficulty))
	plan.star_lap = random.between(1, laps - 2)
	plan.last_lap = laps - 1
	# Endings take turns, so the same one never comes twice in a row.
	plan.ending = ((SeededRandom.combine(_run_seed, number / LevelEnding.TOTAL) + number * 5) % LevelEnding.TOTAL) as LevelEnding.Kind
	_plan_accidents(plan, laps, random)
	_plan_world(plan, laps, SeededRandom.new(SeededRandom.combine(level_seed, 3000)))
	level.mood = plan.mood
	if plan.special != SpecialMission.Kind.NONE:
		level.title = SpecialMission.TITLES[plan.special]
		level.command = SpecialMission.COMMANDS[plan.special]
	var drafts: Array[LapDraft] = _create_laps(plan, laps, level_seed, deck, report)
	for lap: int in laps:
		_append(level, drafts[lap].lap, lap)
	if plan.special == SpecialMission.Kind.FLOOD:
		# The fire is the same everywhere, so it is one piece and not one per lap.
		level.pieces.assign(level.pieces.filter(func(piece: PieceSpec) -> bool: return piece.type != PieceTypes.TIDE))
		level.pieces.append(SpecialMission.create_tide(level.columns, report.difficulty))
	elif plan.special == SpecialMission.Kind.RULER:
		level.finale = _create_finale(number, report.difficulty, plan.mood)
	elif plan.ending == LevelEnding.Kind.PLAIN or random.chance(25):
		_add_chase(level, random.chance(50))
	_add_rifts(level, plan, SeededRandom.combine(level_seed, 1000), report)
	return report


## Decides where the player falls out of the world, and where out of time.
func _plan_accidents(plan: LapPlan, laps: int, random: SeededRandom) -> void:
	var free: Array[int] = []
	for lap: int in range(1, laps):
		if lap != plan.star_lap:
			free.append(lap)
	var rifts: int = mini(plan.number, RIFTS) if plan.special == SpecialMission.Kind.NONE else SpecialMission.get_rift_count(plan.special)
	for index: int in rifts:
		plan.rift_laps.append(free.pop_at(random.between(0, free.size() - 1)))
	plan.rift_laps.sort()
	if free.is_empty():
		free.append(plan.rift_laps[0])
	var has_clock: bool = plan.number > 1 and not SpecialMission.is_layout(plan.special) and random.chance(CLOCK_CHANCE)
	plan.clock_lap = free[random.between(0, free.size() - 1)] if has_clock else -1


## Where the world shows its own trick, and what the sky is like. After the first tour through all worlds, day is over.
func _plan_world(plan: LapPlan, laps: int, random: SeededRandom) -> void:
	plan.tour = (plan.number - 1) / WORLDS
	plan.mood = SpecialMission.get_mood(plan.number)
	if SpecialMission.is_layout(plan.special):
		return
	plan.world_laps = [random.between(0, 1)]
	if plan.special == SpecialMission.Kind.NONE and plan.number > 1:
		plan.world_laps.append(laps - 1 - random.between(0, 1))
	if plan.tour > 0 and plan.mood == LevelDefinition.Mood.DAY:
		var is_night: bool = (SeededRandom.combine(_run_seed, plan.number % WORLDS) + plan.tour) % 2 == 0
		plan.mood = LevelDefinition.Mood.NIGHT if is_night else LevelDefinition.Mood.STORM
	if plan.mood == LevelDefinition.Mood.NIGHT or plan.mood == LevelDefinition.Mood.STORM:
		var first: int = random.between(1, 2)
		plan.weather_laps = [first, first + 2]


## The ruler behind the exit. Those who come back are in a greater hurry.
func _create_finale(number: int, difficulty: int, mood: LevelDefinition.Mood) -> LevelDefinition:
	var turn: int = number / SpecialMission.RULER_EVERY - 1
	var ruler: int = turn % RULERS.size()
	var arena: LevelDefinition = RiftBuilder.build_arena(RULERS[ruler], difficulty, mini(turn / RULERS.size() * 8, 32))
	arena.id = &"finale"
	arena.mood = mood
	arena.title = RULER_TITLES[ruler]
	arena.command = RULER_COMMANDS[ruler]
	return arena


## The worlds behind the rifts take turns, from one level to the next.
func _add_rifts(level: LevelDefinition, plan: LapPlan, rift_seed: int, report: GenerationReport) -> void:
	var first: int = maxi(plan.number * RIFTS - RIFTS - 1, 0)
	var vortices: Array[PieceSpec] = level.pieces.filter(func(piece: PieceSpec) -> bool: return piece.type == PieceTypes.VORTEX)
	var drafts: Array[LapDraft] = []
	for index: int in vortices.size():
		drafts.append(LapDraft.new())
	var create: Callable = func(index: int) -> void:
		_create_rift(drafts[index], RiftBuilder.ORDER[(first + index) % RiftBuilder.TOTAL], SeededRandom.combine(rift_seed, first + index), report.difficulty)
	_run_parallel(create, drafts.size())
	for index: int in vortices.size():
		var draft: LapDraft = drafts[index]
		report.rejected_laps += draft.attempt
		if draft.lap == null:
			# Nobody falls into a world without a way out.
			level.pieces.erase(vortices[index])
			continue
		if draft.trial != null:
			draft.trial.add_to(report)
		vortices[index].phase = level.rifts.size()
		level.rifts.append(draft.lap)


## Runs on a thread of its own, and touches nothing but its draft.
func _create_rift(draft: LapDraft, kind: RiftBuilder.Kind, rift_seed: int, level_difficulty: int) -> void:
	for attempt: int in RIFT_ATTEMPTS:
		var random := SeededRandom.new(SeededRandom.combine(rift_seed, attempt))
		draft.attempt = attempt
		# It gets easier with every attempt that turned out to be impossible.
		var rift: LevelDefinition = RiftBuilder.build(kind, random, level_difficulty * (RIFT_ATTEMPTS - attempt) / RIFT_ATTEMPTS)
		if not rift.is_arena:
			draft.trial = LapTrial.new(rift, _config)
			for part: int in LapTrial.PARTS:
				draft.trial.play(part)
			if not draft.trial.is_passed():
				continue
		draft.lap = rift
		return


func _run_parallel(job: Callable, count: int) -> void:
	if is_urgent:
		ParallelWork.run(job, count, URGENT_THREADS, Thread.PRIORITY_NORMAL)
	else:
		ParallelWork.run(job, count, QUIET_THREADS, Thread.PRIORITY_LOW)


## From 0 to 100. Rises quickly at first, then ever more slowly, and moves in waves.
static func get_difficulty(number: int) -> int:
	# Slowly: mission 10 is at about a third, mission 50 at three fifths, and it never passes four fifths.
	var base: int = 6 + 70 * (number - 1) / (number + 14)
	return clampi(base + RHYTHM[(number - 1) % RHYTHM.size()], 0, 100)


## Lays out all laps and plays them together. Each lap depends on what came before it, so after a failure that lap and
## all behind it are laid out again. That is rare, and gives the same level as trying one lap after the other.
func _create_laps(plan: LapPlan, laps: int, level_seed: int, deck: SurpriseDeck, report: GenerationReport) -> Array[LapDraft]:
	var drafts: Array[LapDraft] = []
	var attempt: int = 0
	while drafts.size() < laps:
		var from: int = drafts.size()
		while drafts.size() < laps:
			plan.lap = drafts.size()
			var draft := LapDraft.new()
			draft.attempt = attempt if plan.lap == from else 0
			draft.recent.assign([] if plan.lap == 0 else drafts[-1].recent)
			draft.deck = deck.copy() if plan.lap == 0 else drafts[-1].deck.copy()
			var lap_seed: int = SeededRandom.combine(level_seed, plan.lap + 1)
			if draft.attempt < LAP_ATTEMPTS:
				# Bad luck, or a trick that does not work here. Others get their chance.
				for index: int in draft.attempt - 1:
					draft.deck.draw()
				draft.lap = _lay_out(plan, SeededRandom.new(SeededRandom.combine(lap_seed, draft.attempt)), _soften(plan, draft.attempt, report.difficulty), draft.recent, draft.deck)
			else:
				draft.lap = _lay_out_simple(plan, SeededRandom.new(lap_seed))
				report.fallback_laps += 1
			draft.trial = LapTrial.new(draft.lap, _config)
			drafts.append(draft)
		var play: Callable = func(part: int) -> void:
			drafts[from + part / LapTrial.PARTS].trial.play(part % LapTrial.PARTS)
		_run_parallel(play, (laps - from) * LapTrial.PARTS)
		attempt = 0
		for index: int in range(from, laps):
			var draft: LapDraft = drafts[index]
			draft.trial.add_to(report)
			if not draft.trial.is_passed() and draft.attempt < LAP_ATTEMPTS:
				report.rejected_laps += 1
				attempt = draft.attempt + 1
				drafts.resize(index)
				break
	return drafts


## A single danger has no other tricks to try instead, so it gets easier.
func _soften(plan: LapPlan, attempt: int, difficulty: int) -> int:
	return difficulty * (LAP_ATTEMPTS - attempt) / LAP_ATTEMPTS if SpecialMission.is_layout(plan.special) else difficulty


func _lay_out(plan: LapPlan, random: SeededRandom, difficulty: int, recent: Array[StringName],
		deck: SurpriseDeck) -> LevelDefinition:
	var to := LapBuilder.new()
	to.rise_to(SpecialMission.get_ground_row(plan.special))
	to.ground(SAFE_START)
	if plan.lap == plan.star_lap:
		_place_star(to)
	if SpecialMission.is_layout(plan.special):
		return _lay_out_special(plan, to, random, difficulty)
	var length: int = random.between(84, 100)
	# Food waits in every lap, early in the very first one, so that nobody plays for long without power.
	var extras: Dictionary[StringName, int] = {PieceTypes.FOOD: to.column if plan.lap == 0 else random.between(20, 60)}
	if plan.rift_laps.has(plan.lap):
		extras[PieceTypes.VORTEX] = random.between(24, 70)
	if plan.lap == plan.clock_lap:
		extras[PieceTypes.REWINDER] = random.between(24, 70)
	var water: Water = _get_water(plan.number)
	if water == Water.SEA or (water == Water.LAKES and random.chance(LAKE_CHANCE)):
		extras[SEA_EXTRA] = random.between(14, 40)
	if plan.lap != plan.star_lap:
		extras[PieceTypes.BOUNTY] = random.between(16, 76)
	if plan.world_laps.has(plan.lap):
		extras[WORLD_EXTRA] = random.between(14, 66)
	if plan.weather_laps.has(plan.lap):
		extras[WEATHER_EXTRA] = random.between(14, 66)
	var until_trick: int = _get_pause(random, difficulty)
	var arc: LapArc.Shape = LapArc.choose(plan.number, plan.lap, plan.last_lap)
	var was_tense: bool = false
	while to.column < length:
		_place_extras(plan, to, extras, to.column, random, difficulty)
		# The lap follows an arc: calm, building, a peak, and letting go.
		var tension: float = LapArc.get_tension(arc, float(to.column) / length)
		var passage: Passage
		if until_trick == 0 and tension >= LapArc.TRICK_FROM:
			passage = deck.draw()
			# The pause between two tricks varies, so that there is no rhythm to learn.
			until_trick = _get_pause(random, difficulty)
		else:
			until_trick = maxi(until_trick - 1, 0)
			passage = _choose(plan.number, random, recent)
			recent.append(passage.kind)
			if recent.size() > 2:
				recent.pop_front()
		passage.build(to, random, clampi(roundi(difficulty * tension), 0, 100))
		to.ground(random.between(1, 2))
		to.climb(random.between(-2, 2))
		to.ground(random.between(2, 3))
		if was_tense and tension < LapArc.CALM:
			# After a peak: open ground, to breathe and to look ahead, and something to pick up for having come through.
			var rest: int = random.between(4, 6)
			to.glimmer_line(to.column + 1, to.row - 2, rest - 2)
			to.ground(rest)
		was_tense = tension >= LapArc.PEAK if tension >= LapArc.CALM else false
	# A long passage may have passed the place of some.
	_place_extras(plan, to, extras, maxi(length, 100), random, difficulty)
	if plan.lap == plan.last_lap and plan.special != SpecialMission.Kind.RULER:
		LevelEnding.build(to, random, plan.ending)
	var finished: LevelDefinition = _close(to)
	if plan.special == SpecialMission.Kind.ECHO:
		SpecialMission.add_echoes(finished)
	return finished


## Places everything that is due before a column, once.
func _place_extras(plan: LapPlan, to: LapBuilder, extras: Dictionary[StringName, int], until: int, random: SeededRandom, difficulty: int) -> void:
	for extra: StringName in extras.keys():
		if extras[extra] > until:
			continue
		extras.erase(extra)
		match extra:
			PieceTypes.FOOD:
				_place_food(to, random)
			PieceTypes.VORTEX:
				to.piece(PieceTypes.VORTEX, Rect2i(to.column + 1, to.row - 1, 3, 1))
				to.ground(5)
			PieceTypes.REWINDER:
				_place_clock(to)
			PieceTypes.BOUNTY:
				_place_bounty(to, random)
			SEA_EXTRA:
				var is_sea: bool = _get_water(plan.number) == Water.SEA
				SeaBuilder.new(to, random, difficulty).build_sea(random.between(36, 46) if is_sea else random.between(16, 24))
			WORLD_EXTRA:
				_place_world_trick(plan, to, random, difficulty)
			WEATHER_EXTRA:
				var danger: Passage = GhostWalkPassage.new() if plan.mood == LevelDefinition.Mood.NIGHT else ThunderFieldPassage.new()
				danger.build(to, random, difficulty)
				to.ground(3)


func _get_water(number: int) -> Water:
	return _waters[(number - 1) % _waters.size()]


## The second one of a level shows its other side. Whoever comes back to a world finds that it has learned something.
func _place_world_trick(plan: LapPlan, to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	var trick: Passage = WorldTrickPassage.new((plan.number - 1) % WORLDS)
	if plan.tour > 0 or plan.lap != plan.world_laps[0]:
		trick = GrownPassage.new(trick)
	trick.build(to, random, difficulty)
	to.ground(3)


## A lap that is one single danger from the beginning to the end.
func _lay_out_special(plan: LapPlan, to: LapBuilder, random: SeededRandom, difficulty: int) -> LevelDefinition:
	_place_food(to, random)
	if plan.lap != plan.star_lap:
		to.piece(PieceTypes.BOUNTY, Rect2i(to.column + 1, to.row - 1, 1, 1))
		to.ground(3)
	SpecialMission.lay_out(plan.special, to, random, difficulty)
	var lap: LevelDefinition = _close(to, SpecialMission.get_ground_row(plan.special))
	if plan.special == SpecialMission.Kind.FLOOD:
		lap.pieces.append(SpecialMission.create_tide(lap.columns, difficulty))
	return lap


## A star on free ground, and a trail of glimmers that shows what to do.
func _place_star(to: LapBuilder) -> void:
	to.piece(PieceTypes.FOOD, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 0, 0, STAR)
	to.glimmer_line(to.column + 3, to.row - 1, 8)
	to.ground(12)


func _place_food(to: LapBuilder, random: SeededRandom) -> void:
	to.piece(PieceTypes.FOOD, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 0, 0, POWER_FOODS[random.between(0, POWER_FOODS.size() - 1)])
	to.ground(3)


## How many ordinary passages come before the next trick. In harder levels there is often no rest at all.
func _get_pause(random: SeededRandom, difficulty: int) -> int:
	return 0 if random.chance(50 + difficulty / 3) else 1


## An alarm clock on open ground, so that nobody can say there was no room to jump.
func _place_clock(to: LapBuilder) -> void:
	to.ground(11)
	to.piece(PieceTypes.REWINDER, Rect2i(to.column, to.row - 1, 1, 1), Vector2i(-11, 0), 0, 0, &"", 470)
	to.ground(3)


## Treasure nobody is told about: under the ground, or on legs.
func _place_bounty(to: LapBuilder, random: SeededRandom) -> void:
	if random.chance(45):
		to.ground(2)
		to.piece(PieceTypes.BOUNTY, Rect2i(to.column, to.row - 1, 9, 1), Vector2i.ZERO, 0, 0, BountyModel.LIVELY)
		to.ground(11)
	else:
		to.piece(PieceTypes.BOUNTY, Rect2i(to.column + 2, to.row - 1, 1, 1))
		to.ground(5)


## A gentle lap that is always possible.
func _lay_out_simple(plan: LapPlan, random: SeededRandom) -> LevelDefinition:
	var to := LapBuilder.new()
	if plan.special == SpecialMission.Kind.FLOOD:
		to.rise_to(SpecialMission.get_ground_row(plan.special))
		while to.column < 84:
			to.ground(random.between(6, 9))
			to.gap(2)
		return _close(to, to.row)
	to.ground(SAFE_START)
	while to.column < 84:
		GapsPassage.new().build(to, random, 0)
		RestPassage.new().build(to, random, 0)
	return _close(to)


func _close(to: LapBuilder, row: int = Playfield.FLOOR_ROW) -> LevelDefinition:
	to.rise_to(row)
	to.ground(SAFE_END)
	var lap: LevelDefinition = to.finish()
	lap.spawn = Vector2i(2, row - 1)
	lap.exit = Vector2i(lap.columns - 3, row - 1)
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
func _add_chase(level: LevelDefinition, is_teasing: bool) -> void:
	var ground := PlatformSpec.new()
	ground.id = &"chase"
	ground.cells = Rect2i(level.columns, Playfield.FLOOR_ROW, CHASE_COLUMNS, Playfield.ROWS - Playfield.FLOOR_ROW)
	level.platforms.append(ground)
	level.pieces.append(PieceSpec.create(PieceTypes.RUNAWAY_DOOR, level.get_exit_cells(), Vector2i(CHASE_COLUMNS, 0),
			CHASE_JUMPS, 0, RunawayDoorModel.TEASING if is_teasing else &"", CHASE_REACH))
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
	for cells: Rect2i in lap.waters:
		level.waters.append(Rect2i(cells.position + offset, cells.size))
	for piece: PieceSpec in lap.pieces:
		piece.cells.position += offset
		level.pieces.append(piece)
	for cell: Vector2i in lap.glimmers:
		level.glimmers.append(cell + offset)
	level.exit = lap.exit + offset
	level.columns += lap.columns

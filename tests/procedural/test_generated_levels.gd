extends GutTest
## The endless levels: always the same for the same seed, always possible, and varied.

const RUN_SEED: int = 20261223
## Changes whenever the same seed gives a different level. Then raise LevelGenerator.VERSION and update this.
const PINNED_LEVEL: int = 764399478

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _describe(level: LevelDefinition) -> String:
	var parts: PackedStringArray = [level.title, str(level.columns), str(level.spawn), str(level.exit), str(level.checkpoints), str(level.spikes), str(level.glimmers)]
	for platform: PlatformSpec in level.platforms:
		parts.append(str(platform.cells))
	for piece: PieceSpec in level.pieces:
		parts.append("%s %s %s %d %d %s %d" % [piece.type, piece.cells, piece.travel, piece.period, piece.phase, piece.variant, piece.reach])
	return "|".join(parts)


func test_same_seed_gives_the_same_level() -> void:
	var first: String = _describe(LevelGenerator.new(RUN_SEED, _config).get_level(3))
	assert_eq(_describe(LevelGenerator.new(RUN_SEED, _config).get_level(3)), first)
	assert_ne(_describe(LevelGenerator.new(RUN_SEED + 1, _config).get_level(3)), first)
	assert_eq(first.hash(), PINNED_LEVEL)


func test_levels_do_not_depend_on_the_order_of_creation() -> void:
	var generator := LevelGenerator.new(RUN_SEED, _config)
	generator.get_level(9)
	assert_eq(_describe(generator.get_level(2)), _describe(LevelGenerator.new(RUN_SEED, _config).get_level(2)))


func test_difficulty_rises_in_waves_and_stays_in_range() -> void:
	assert_eq(LevelGenerator.get_difficulty(1), 0)
	assert_gt(LevelGenerator.get_difficulty(9), LevelGenerator.get_difficulty(4))
	assert_lt(LevelGenerator.get_difficulty(10), LevelGenerator.get_difficulty(9), "a rest after the challenge")
	for number: int in [1, 100, 10_000, 1_000_000_000]:
		assert_between(LevelGenerator.get_difficulty(number), 0, 100)


func test_route_finder_reports_an_impossible_level() -> void:
	var level: LevelDefinition = LevelFixtures.flat()
	level.platforms.append(LevelFixtures.platform(&"wall", Rect2i(15, 4, 2, 10)))
	var route: Route = RouteFinder.new(_config).find(level)
	assert_false(route.is_found)
	assert_between(route.farthest_x, 850.0, 900.0, "it says where the way ends")


func test_background_source_gives_the_same_levels() -> void:
	var source := BackgroundLevelSource.new(LevelGenerator.new(RUN_SEED, _config))
	source.prepare(1)
	source.prepare(2)
	assert_eq(_describe(source.get_level(2)), _describe(LevelGenerator.new(RUN_SEED, _config).get_level(2)))
	assert_true(source.is_ready(2))
	source.finish()


func test_no_trick_comes_back_before_all_others() -> void:
	var tricks: Array[Passage] = PassageCatalog.create_all().filter(func(passage: Passage) -> bool: return passage.kind == Passage.TRICK)
	assert_gt(tricks.size(), 8)
	var deck := SurpriseDeck.new(tricks)
	var random := SeededRandom.new(3)
	for round_number: int in 3:
		var seen: Dictionary[Passage, bool] = {}
		for index: int in tricks.size():
			seen[deck.draw(random)] = true
		assert_eq(seen.size(), tricks.size())


func test_even_the_first_levels_hold_many_different_pieces() -> void:
	var generator := LevelGenerator.new(RUN_SEED, _config)
	for number: int in [1, 2, 3]:
		var types: Dictionary[StringName, bool] = {}
		for piece: PieceSpec in generator.get_level(number).pieces:
			types[piece.type] = true
		assert_gt(types.size(), 6, "level %d" % number)


func test_title_stroll_never_dies_and_reaches_the_end() -> void:
	for level_seed: int in [1, 22, 333]:
		var level: LevelDefinition = TitleLevel.create(level_seed)
		assert_eq(LevelStructureValidator.new().check(level).size(), 0)
		var simulation := LevelSimulation.new(level, _config)
		var input := StrollInput.new(level, simulation.probe)
		var tracker := LevelTracker.new(level)
		for index: int in 60 * 400:
			simulation.step(input.poll())
			tracker.update(simulation.probe)
			if simulation.is_dead() or tracker.is_finished:
				break
		assert_eq(simulation.cause, &"", "seed %d" % level_seed)
		assert_true(tracker.is_finished, "seed %d stopped at column %d" % [level_seed, int(simulation.probe.feet.x / Playfield.CELL)])

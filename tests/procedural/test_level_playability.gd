extends GutTest
## Whole levels, played from start to exit.

const RUN_SEED: int = 20261223

var _config: PlayerMotionConfig = LevelFixtures.motion()


func test_sampled_levels_are_valid_long_and_possible_from_start_to_exit() -> void:
	var generator := LevelGenerator.new(RUN_SEED, _config)
	for number: int in [1, 4, 8, 50]:
		var report: GenerationReport = generator.generate(number)
		assert_eq(LevelStructureValidator.new().check(report.level).size(), 0, "level %d" % number)
		assert_between(report.level.get_lap_count(), LevelGenerator.MIN_LAPS, LevelGenerator.MAX_LAPS)
		assert_gt(report.route_seconds, 55.0, "even a perfect player needs about a minute")
		assert_gt(report.level.glimmers.size(), 40)
		var stars: Array[PieceSpec] = report.level.pieces.filter(func(piece: PieceSpec) -> bool: return piece.variant == PlayerPerks.STAR)
		assert_eq(stars.size(), 1, "every level has one star rush")
		assert_eq(report.fallback_laps, 0)
		_assert_playable(report.level, number)


## Plays the found route again, in a new simulation and without the handicap of the search.
func _assert_playable(level: LevelDefinition, number: int) -> void:
	var route: Route = RouteFinder.new(_config, 1.0).find(level, 20000)
	assert_true(route.is_found, "level %d as a whole, stopped at column %d" % [number, int(route.farthest_x / Playfield.CELL)])
	var simulation := LevelSimulation.new(level, _config)
	simulation.food_enabled = false
	var tracker := LevelTracker.new(level)
	for intent: PlayerIntent in route.get_intents():
		simulation.step(intent)
		tracker.update(simulation.probe)
	assert_eq(simulation.cause, &"")
	assert_eq(tracker.lap, level.get_lap_count() - 1)
	assert_true(tracker.is_finished)

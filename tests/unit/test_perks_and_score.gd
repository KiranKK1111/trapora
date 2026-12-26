extends GutTest
## Food effects, and what everything is worth.

var _level: LevelDefinition


func before_each() -> void:
	_level = LevelFixtures.flat()


func _simulate() -> LevelSimulation:
	return LevelSimulation.new(_level, LevelFixtures.motion())


func _run_right(simulation: LevelSimulation, steps: int) -> void:
	for index: int in steps:
		if not simulation.is_dead():
			simulation.step(PlayerIntent.new(1.0))


func _food(kind: StringName, column: int = 6) -> PieceSpec:
	return PieceSpec.create(PieceTypes.FOOD, Rect2i(column, 13, 1, 1), Vector2i.ZERO, 0, 0, kind)


func test_berry_survives_one_hit_but_not_a_second() -> void:
	_level.pieces = [_food(PlayerPerks.BERRY)]
	_level.spikes = [Rect2i(10, 13, 1, 1), Rect2i(24, 13, 1, 1)]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 90)
	assert_false(simulation.is_dead())
	assert_false(simulation.perks.has_shield, "it is used up")
	_run_right(simulation, 200)
	assert_eq(simulation.cause, LevelSimulation.CAUSE_THORNS)


func test_star_walks_through_danger_and_defeats_foes() -> void:
	_level.pieces = [_food(PlayerPerks.STAR), PieceSpec.create(PieceTypes.CRAWLER, Rect2i(12, 13, 3, 1), Vector2i.ZERO, 40)]
	_level.spikes = [Rect2i(9, 13, 2, 1)]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 150)
	assert_false(simulation.is_dead())
	assert_true((simulation.pieces.models[1] as CrawlerModel).is_squashed)


func test_star_does_not_help_against_falling() -> void:
	_level.pieces = [_food(PlayerPerks.STAR)]
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 9, 4))]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 200)
	assert_eq(simulation.cause, LevelSimulation.CAUSE_FALL)


func _get_double_jump_height(kind: StringName) -> float:
	_level.pieces = [_food(kind, 3)]
	var simulation: LevelSimulation = _simulate()
	simulation.step(PlayerIntent.new())
	var highest: float = simulation.probe.feet.y
	for index: int in 70:
		simulation.step(PlayerIntent.new(0.0, index == 0 or index == 20, index < 18 or index >= 20))
		highest = minf(highest, simulation.probe.feet.y)
	return 840.0 - highest


func test_dandelion_gives_one_more_jump_in_the_air() -> void:
	assert_gt(_get_double_jump_height(PlayerPerks.DANDELION), _get_double_jump_height(&"fruit") + 80.0)


func test_death_takes_the_perks_and_brings_the_food_back() -> void:
	_level.pieces = [_food(PlayerPerks.BERRY)]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 60)
	assert_true(simulation.perks.has_shield)
	simulation.place(Vector2(200.0, 840.0))
	assert_false(simulation.perks.has_shield)
	assert_false((simulation.pieces.models[0] as FoodModel).is_eaten)


func test_levels_are_proven_without_food() -> void:
	_level.pieces = [_food(PlayerPerks.STAR)]
	var simulation: LevelSimulation = _simulate()
	simulation.food_enabled = false
	_run_right(simulation, 60)
	assert_eq(simulation.perks.star_time, 0.0)


func _squashed() -> PieceModel:
	var foe: PieceModel = PieceTypes.create_model(PieceSpec.create(PieceTypes.CRAWLER, Rect2i(8, 13, 3, 1), Vector2i.ZERO, 40))
	foe.event = &"stomp"
	return foe


func test_kills_without_landing_double_each_time() -> void:
	var score := ScoreKeeper.new()
	score.update(true)
	assert_eq([score.rate(0, _squashed()), score.rate(1, _squashed()), score.rate(2, _squashed())], [100, 200, 400])
	score.update(true)
	assert_eq(score.rate(3, _squashed()), 100, "landing ends the series")


func test_a_piece_pays_only_once() -> void:
	var score := ScoreKeeper.new()
	assert_eq(score.rate(4, _squashed()), 100)
	score.update(true)
	assert_eq(score.rate(4, _squashed()), 0)


func test_stars_reward_collecting_and_care() -> void:
	var stats := AttemptStats.new()
	stats.glimmer_total = 10
	stats.deaths = 9
	assert_eq(ScoreKeeper.get_stars(stats), 1)
	stats.collected = [0, 1, 2, 3, 4, 5, 6]
	assert_eq(ScoreKeeper.get_stars(stats), 2)
	stats.deaths = ScoreKeeper.STAR_DEATHS
	assert_eq(ScoreKeeper.get_stars(stats), 3)


func test_bonus_for_a_perfect_level() -> void:
	var stats := AttemptStats.new()
	stats.glimmer_total = 1
	stats.collected = [0]
	assert_eq(ScoreKeeper.get_bonus(stats), ScoreKeeper.LEVEL + ScoreKeeper.NO_DEATHS + ScoreKeeper.ALL_GLIMMERS)
	stats.deaths = 1
	stats.collected = []
	assert_eq(ScoreKeeper.get_bonus(stats), ScoreKeeper.LEVEL)

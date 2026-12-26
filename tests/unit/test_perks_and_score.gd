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


func _simulate_with(power: PlayerPerks.Power) -> LevelSimulation:
	var simulation: LevelSimulation = _simulate()
	simulation.perks.power = power
	return simulation


func _crawler(column: int) -> PieceSpec:
	return PieceSpec.create(PieceTypes.CRAWLER, Rect2i(column, 13, 2, 1), Vector2i.ZERO, 40)


func test_food_raises_the_power_up_to_the_highest() -> void:
	var perks := PlayerPerks.new()
	for index: int in PlayerPerks.HIGHEST + 2:
		perks.apply(PlayerPerks.POWER_FOODS[0])
	assert_eq(perks.power, PlayerPerks.Power.LEGEND, "the sixth has to be won first")
	perks.limit = PlayerPerks.HIGHEST
	for index: int in PlayerPerks.HIGHEST + 2:
		perks.apply(PlayerPerks.POWER_FOODS[index % PlayerPerks.POWER_FOODS.size()])
	assert_eq(perks.power, PlayerPerks.HIGHEST)
	perks.apply(&"fruit")
	assert_eq(perks.star_time, 0.0)


func test_every_power_level_takes_one_hit() -> void:
	_level.pieces = [_food(&"berry")]
	_level.spikes = [Rect2i(10, 13, 1, 1), Rect2i(24, 13, 1, 1)]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 90)
	assert_false(simulation.is_dead())
	assert_eq(simulation.perks.power, 0, "it is used up")
	_run_right(simulation, 200)
	assert_eq(simulation.cause, LevelSimulation.CAUSE_THORNS)


func test_sparks_defeat_a_creature_ahead_but_not_one_in_disguise() -> void:
	_level.pieces = [_crawler(9), PieceSpec.create(PieceTypes.MIMIC, Rect2i(7, 13, 3, 1), Vector2i.ZERO, 0, 0, &"fruit", 60)]
	var simulation: LevelSimulation = _simulate_with(PlayerPerks.Power.SPARKS)
	for index: int in 60:
		simulation.step(PlayerIntent.new())
	assert_true((simulation.pieces.models[0] as FoeModel).is_squashed)
	assert_false((simulation.pieces.models[1] as FoeModel).is_squashed)


func test_no_sparks_below_their_level() -> void:
	_level.pieces = [_crawler(9)]
	var simulation: LevelSimulation = _simulate_with(PlayerPerks.Power.HEART)
	for index: int in 60:
		simulation.step(PlayerIntent.new())
	assert_false((simulation.pieces.models[0] as FoeModel).is_squashed)


func test_landing_with_thunder_defeats_creatures_on_both_sides() -> void:
	_level.spawn = Vector2i(9, 13)
	_level.pieces = [_crawler(5), _crawler(12), _crawler(20)]
	var simulation: LevelSimulation = _simulate_with(PlayerPerks.Power.THUNDER)
	simulation.strikes._pause = 100.0
	for index: int in 70:
		simulation.step(PlayerIntent.new(0.0, index == 0, index < 30))
	var squashed: Array = simulation.pieces.models.map(func(model: PieceModel) -> bool: return (model as FoeModel).is_squashed)
	assert_eq(squashed, [true, true, false])


func test_legend_defeats_on_contact() -> void:
	_level.pieces = [_crawler(9)]
	var simulation: LevelSimulation = _simulate_with(PlayerPerks.Power.LEGEND)
	simulation.strikes._pause = 100.0
	_run_right(simulation, 90)
	assert_true((simulation.pieces.models[0] as FoeModel).is_squashed)
	assert_eq(simulation.perks.power, PlayerPerks.Power.LEGEND)


func test_star_walks_through_danger_and_defeats_foes() -> void:
	_level.pieces = [_food(PlayerPerks.STAR), PieceSpec.create(PieceTypes.CRAWLER, Rect2i(12, 13, 3, 1), Vector2i.ZERO, 40)]
	_level.spikes = [Rect2i(9, 13, 2, 1)]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 150)
	assert_false(simulation.is_dead())
	assert_true((simulation.pieces.models[1] as CrawlerModel).is_squashed)


func test_rush_is_faster_and_lasts_ten_to_fifteen_seconds() -> void:
	_level = LevelFixtures.flat(300)
	var simulation: LevelSimulation = _simulate()
	simulation.perks.apply(PlayerPerks.STAR)
	var steps: int = 0
	var fastest: float = 0.0
	while simulation.perks.is_rushing():
		simulation.step(PlayerIntent.new(1.0))
		fastest = maxf(fastest, simulation.probe.velocity.x)
		steps += 1
	assert_between(steps / 60.0, 10.0, 15.0)
	assert_gt(fastest, LevelFixtures.motion().run_speed * 1.4)
	assert_true(simulation.perks.is_safe(), "a moment to get used to normal speed")
	_run_right(simulation, 60)
	assert_almost_eq(simulation.probe.velocity.x, LevelFixtures.motion().run_speed, 1.0)


func test_rush_crosses_a_pit_and_does_not_end_above_it() -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 9, 4)), LevelFixtures.platform(&"right", Rect2i(25, 14, 7, 4))]
	var simulation: LevelSimulation = _simulate()
	simulation.perks.apply(PlayerPerks.STAR)
	simulation.perks.star_time = 0.8
	_run_right(simulation, 60)
	assert_true(simulation.is_on_light)
	assert_eq(simulation.probe.feet.y, 840.0)
	_run_right(simulation, 100)
	assert_false(simulation.is_dead())
	assert_false(simulation.perks.is_rushing())
	assert_gt(simulation.probe.feet.x, 25.0 * 60.0)


func test_rush_runs_up_a_wall() -> void:
	_level.platforms.append(LevelFixtures.platform(&"wall", Rect2i(10, 6, 3, 8)))
	var simulation: LevelSimulation = _simulate()
	simulation.perks.apply(PlayerPerks.STAR)
	_run_right(simulation, 120)
	assert_gt(simulation.probe.feet.x, 14.0 * 60.0)


func _get_double_jump_height(power: PlayerPerks.Power) -> float:
	var simulation: LevelSimulation = _simulate_with(power)
	var highest: float = simulation.probe.feet.y
	for index: int in 70:
		simulation.step(PlayerIntent.new(0.0, index == 0 or index == 20, index < 18 or index >= 20))
		highest = minf(highest, simulation.probe.feet.y)
	return 840.0 - highest


func test_wings_give_one_more_jump_in_the_air() -> void:
	assert_gt(_get_double_jump_height(PlayerPerks.Power.WINGS), _get_double_jump_height(PlayerPerks.Power.SPARKS) + 60.0)


func test_a_new_try_brings_the_food_back() -> void:
	_level.pieces = [_food(&"berry")]
	var simulation: LevelSimulation = _simulate()
	_run_right(simulation, 60)
	assert_eq(simulation.perks.power, 1)
	simulation.place(Vector2(200.0, 840.0))
	assert_eq(simulation.perks.power, 0)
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


func test_the_phoenix_returns_from_a_fall_for_one_step_of_power() -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 12, 4)), LevelFixtures.platform(&"right", Rect2i(24, 14, 36, 4))]
	var simulation: LevelSimulation = _simulate_with(PlayerPerks.Power.PHOENIX)
	var rises: int = 0
	for index: int in 60 * 6:
		if not simulation.is_dead():
			simulation.step(PlayerIntent.new(1.0 if simulation.perks.power == PlayerPerks.Power.PHOENIX else 0.0))
			rises += int(simulation.has_risen)
	assert_eq(rises, 1)
	assert_false(simulation.is_dead())
	assert_eq(simulation.perks.power, PlayerPerks.Power.LEGEND)
	assert_between(simulation.probe.feet.x, 9.0 * Playfield.CELL, 12.5 * Playfield.CELL)
	assert_true(simulation.probe.on_floor)
	for index: int in 60 * 4:
		if not simulation.is_dead():
			simulation.step(PlayerIntent.new(1.0))
	assert_eq(simulation.cause, LevelSimulation.CAUSE_FALL, "but only once")

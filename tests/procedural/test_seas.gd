extends GutTest
## Generated water: every stretch can be swum, and worlds have as much of it as they should.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func test_whole_seas_can_be_crossed_both_times() -> void:
	var finder := RouteFinder.new(_config)
	var pieces: Dictionary[StringName, bool] = {}
	for number: int in 4:
		var difficulty: int = [0, 40, 70, 100][number]
		var to := LapBuilder.new()
		to.ground(7)
		SeaBuilder.new(to, SeededRandom.new(number * 97 + 3), difficulty).build_sea(56)
		to.climb(-Playfield.ROWS)
		to.ground(6)
		var lap: LevelDefinition = to.finish()
		lap.spawn = Vector2i(2, 13)
		lap.exit = Vector2i(lap.columns - 3, 13)
		var label: String = "difficulty %d" % difficulty
		assert_eq(LevelStructureValidator.new().check(lap).size(), 0, label)
		assert_true(finder.find(lap).is_found, label)
		assert_true(finder.find(lap, RouteFinder.DEFAULT_EXPANSIONS, true).is_found, label + " the second time")
		for piece: PieceSpec in lap.pieces:
			pieces[piece.type] = true
	assert_gt(pieces.size(), 4, "many dangers live there")


func test_sea_worlds_have_more_water_than_others() -> void:
	var generator := LevelGenerator.new(777, _config, [LevelGenerator.Water.SEA, LevelGenerator.Water.LAKES, LevelGenerator.Water.DRY])
	var columns: Array[int] = [0, 0, 0]
	for number: int in 3:
		var level: LevelDefinition = generator.get_level(number + 1)
		assert_eq(LevelStructureValidator.new().check(level).size(), 0)
		for water: Rect2i in level.waters:
			columns[number] += water.size.x
	assert_gt(columns[0], columns[1])
	assert_gt(columns[1], 0)
	assert_eq(columns[2], 0)

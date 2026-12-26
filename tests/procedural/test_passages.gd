extends GutTest
## Every building block of the levels, proven on its own.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func test_every_passage_can_be_finished_at_every_difficulty() -> void:
	var finder := RouteFinder.new(_config)
	for passage: Passage in PassageCatalog.create_all():
		for difficulty: int in [0, 50, 100]:
			var builder := LapBuilder.new()
			builder.ground(LevelGenerator.SAFE_START)
			passage.build(builder, SeededRandom.new(difficulty + 7), difficulty)
			builder.climb(-Playfield.ROWS)
			builder.ground(LevelGenerator.SAFE_END)
			var lap: LevelDefinition = builder.finish()
			lap.spawn = Vector2i(2, Playfield.FLOOR_ROW - 1)
			lap.exit = Vector2i(lap.columns - 3, Playfield.FLOOR_ROW - 1)
			var label: String = "%s at %d" % [(passage.get_script() as Script).get_global_name(), difficulty]
			assert_eq(LevelStructureValidator.new().check(lap).size(), 0, label)
			assert_true(finder.find(lap).is_found, label)

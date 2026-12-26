extends GutTest
## Every building block of the levels, proven on its own.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _prove_part(part: int) -> void:
	var passages: Array[Passage] = PassageCatalog.create_all()
	passages.append_array([GhostWalkPassage.new(), ThunderFieldPassage.new()] as Array[Passage])
	var chosen: Array[Passage] = []
	for index: int in passages.size():
		if index % 2 == part:
			chosen.append(passages[index])
	assert_gt(chosen.size(), 30)
	assert_eq(PassageProver.new(_config).prove(chosen), PackedStringArray())


func test_first_half_can_be_finished_at_every_difficulty() -> void:
	_prove_part(0)


func test_second_half_can_be_finished_at_every_difficulty() -> void:
	_prove_part(1)


func test_every_ending_can_be_finished_both_times() -> void:
	var finder := RouteFinder.new(_config)
	for kind: int in LevelEnding.TOTAL:
		for level_seed: int in [1, 2, 3]:
			var builder := LapBuilder.new()
			builder.ground(LevelGenerator.SAFE_START)
			LevelEnding.build(builder, SeededRandom.new(level_seed), kind as LevelEnding.Kind)
			builder.ground(LevelGenerator.SAFE_END)
			var lap: LevelDefinition = builder.finish()
			lap.spawn = Vector2i(2, Playfield.FLOOR_ROW - 1)
			lap.exit = Vector2i(lap.columns - 3, Playfield.FLOOR_ROW - 1)
			var label: String = "ending %d with seed %d" % [kind, level_seed]
			assert_eq(LevelStructureValidator.new().check(lap).size(), 0, label)
			assert_true(finder.find(lap).is_found, label)
			assert_true(finder.find(lap, RouteFinder.DEFAULT_EXPANSIONS, true).is_found, label + " the second time")

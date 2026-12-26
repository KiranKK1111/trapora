extends GutTest

const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")

var _validator := LevelStructureValidator.new()


func _platform(id: StringName, cells: Rect2i) -> PlatformSpec:
	var platform := PlatformSpec.new()
	platform.id = id
	platform.cells = cells
	return platform


func _valid_level() -> LevelDefinition:
	var level := LevelDefinition.new()
	level.spawn = Vector2i(3, 13)
	level.exit = Vector2i(28, 13)
	level.platforms = [_platform(&"ground", Rect2i(0, 14, 32, 4))]
	return level


func _codes(level: LevelDefinition) -> Array[StringName]:
	var codes: Array[StringName] = []
	for issue: LevelIssue in _validator.check(level):
		codes.append(issue.code)
	return codes


func test_practice_levels_are_valid() -> void:
	for level: LevelDefinition in SEQUENCE.levels:
		assert_eq(_codes(level), [] as Array[StringName], level.title)


func test_valid_level_has_no_issues() -> void:
	assert_eq(_codes(_valid_level()), [] as Array[StringName])


func test_rejects_spawn_in_the_air() -> void:
	var level: LevelDefinition = _valid_level()
	level.spawn.y = 9
	assert_has(_codes(level), LevelStructureValidator.UNSUPPORTED)


func test_rejects_exit_inside_a_platform() -> void:
	var level: LevelDefinition = _valid_level()
	level.platforms.append(_platform(&"block", Rect2i(27, 12, 3, 2)))
	assert_has(_codes(level), LevelStructureValidator.OVERLAP)


func test_rejects_pieces_outside_the_screen() -> void:
	var level: LevelDefinition = _valid_level()
	level.exit = Vector2i(32, 13)
	assert_has(_codes(level), LevelStructureValidator.OUT_OF_BOUNDS)


func test_rejects_spikes_near_spawn() -> void:
	var level: LevelDefinition = _valid_level()
	level.spikes = [Rect2i(5, 13, 1, 1)]
	assert_has(_codes(level), LevelStructureValidator.UNSAFE_SPAWN)


func test_rejects_gameplay_under_the_controls() -> void:
	var level: LevelDefinition = _valid_level()
	level.platforms = [_platform(&"ground", Rect2i(0, 16, 32, 2))]
	level.spawn.y = 15
	level.exit.y = 15
	assert_has(_codes(level), LevelStructureValidator.IN_CONTROL_BAND)


func test_rejects_duplicate_platform_ids() -> void:
	var level: LevelDefinition = _valid_level()
	level.platforms.append(_platform(&"ground", Rect2i(10, 5, 2, 1)))
	assert_has(_codes(level), LevelStructureValidator.BAD_PLATFORM_ID)


func test_rejects_an_unsafe_lap_start() -> void:
	var level: LevelDefinition = LevelFixtures.flat(80)
	level.checkpoints = [Vector2i(40, 13)]
	assert_eq(_codes(level), [] as Array[StringName])
	level.spikes = [Rect2i(41, 13, 1, 1)]
	assert_has(_codes(level), LevelStructureValidator.UNSAFE_SPAWN)


func test_there_is_no_last_level() -> void:
	var source := HandcraftedLevelSource.new(SEQUENCE)
	assert_same(source.get_level(1), SEQUENCE.levels[0])
	assert_same(source.get_level(SEQUENCE.levels.size() + 1), SEQUENCE.levels[0])
	assert_not_null(source.get_level(1_000_000_007))

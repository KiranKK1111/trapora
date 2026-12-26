extends GutTest
## Worlds change when somebody comes back to them.

const RUN_SEED: int = 20261223

var _generator := LevelGenerator.new(RUN_SEED, LevelFixtures.motion())


func before_all() -> void:
	_generator.is_urgent = true


func _generate(number: int) -> LevelDefinition:
	var report: GenerationReport = _generator.generate(number)
	assert_eq(LevelStructureValidator.new().check(report.level).size(), 0, "level %d" % number)
	assert_eq(report.fallback_laps, 0, "level %d" % number)
	var stars: Array[PieceSpec] = report.level.pieces.filter(func(piece: PieceSpec) -> bool: return piece.variant == PlayerPerks.STAR)
	assert_eq(stars.size(), 1, "level %d has its star rush" % number)
	return report.level


func _count(level: LevelDefinition, type: StringName) -> int:
	return level.pieces.filter(func(piece: PieceSpec) -> bool: return piece.type == type).size()


func test_worlds_are_different_when_somebody_comes_back() -> void:
	var moods: Dictionary[LevelDefinition.Mood, bool] = {}
	for number: int in range(1, 91):
		var plan := LevelGenerator.LapPlan.new()
		plan.number = number
		plan.special = SpecialMission.of(number)
		_generator._plan_world(plan, 6, SeededRandom.new(number))
		if plan.special != SpecialMission.Kind.NONE:
			continue
		if number <= LevelGenerator.WORLDS:
			assert_eq(plan.mood, LevelDefinition.Mood.DAY, "level %d" % number)
		else:
			assert_true(plan.mood in [LevelDefinition.Mood.NIGHT, LevelDefinition.Mood.STORM], "level %d" % number)
			assert_eq(plan.weather_laps.size(), 2)
			moods[plan.mood] = true
	assert_eq(moods.size(), 2, "night for some worlds and a storm for others")


func test_night_and_storm_bring_their_own_dangers() -> void:
	for number: int in [31, 32, 33, 34]:
		var level: LevelDefinition = _generate(number)
		var danger: StringName = PieceTypes.GHOST if level.mood == LevelDefinition.Mood.NIGHT else PieceTypes.BOLT
		assert_gt(_count(level, danger), 1, "level %d" % number)

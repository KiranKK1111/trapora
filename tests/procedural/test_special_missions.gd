extends GutTest
## Every fifth level breaks the pattern, and every twenty-fifth ends with a ruler.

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


func test_special_missions_take_turns() -> void:
	var met: Dictionary[SpecialMission.Kind, bool] = {}
	var last: SpecialMission.Kind = SpecialMission.Kind.NONE
	for number: int in range(1, 101):
		var kind: SpecialMission.Kind = SpecialMission.of(number)
		assert_eq(kind != SpecialMission.Kind.NONE, number % 5 == 0, "level %d" % number)
		assert_eq(kind == SpecialMission.Kind.RULER, number % 25 == 0, "level %d" % number)
		if kind != SpecialMission.Kind.NONE:
			assert_ne(kind, last, "never the same twice in a row")
			last = kind
			met[kind] = true
	assert_eq(met.size(), SpecialMission.Kind.size() - 1, "all of them come within a hundred levels")


func test_a_mission_in_the_dark() -> void:
	var level: LevelDefinition = _generate(5)
	assert_eq(level.mood, LevelDefinition.Mood.DARK)
	assert_ne(level.command, "")
	assert_null(level.finale)


func test_a_mission_that_is_one_long_chase() -> void:
	var level: LevelDefinition = _generate(10)
	assert_eq(_count(level, PieceTypes.DOOM), level.get_lap_count(), "somebody in every lap")
	assert_true(level.rifts.is_empty())


func test_a_mission_above_the_rising_fire() -> void:
	var level: LevelDefinition = _generate(15)
	assert_eq(_count(level, PieceTypes.TIDE), 1)
	assert_lt(level.exit.y, Playfield.FLOOR_ROW - 1, "the way out is above the fire")


func test_a_mission_on_shaking_ground() -> void:
	assert_eq(_generate(20).mood, LevelDefinition.Mood.QUAKE)


func test_a_ruler_waits_behind_the_exit() -> void:
	var rulers: Dictionary[StringName, bool] = {}
	for number: int in [25, 50, 75, 100]:
		var arena: LevelDefinition = _generator._create_finale(number, 80, LevelDefinition.Mood.DAY)
		assert_eq(LevelStructureValidator.new().check(arena).size(), 0)
		for piece: PieceSpec in arena.pieces:
			if LevelGenerator.RULERS.has(piece.type):
				rulers[piece.type] = true
	assert_eq(rulers.size(), LevelGenerator.RULERS.size(), "a different one each time")
	var level: LevelDefinition = _generate(25)
	assert_not_null(level.finale)
	assert_eq(level.get_finale(), level.finale)
	assert_eq(_count(level, PieceTypes.RUNAWAY_DOOR), 0, "the door has to be reached")


func test_a_mission_with_shadows() -> void:
	assert_gt(_count(_generate(30), PieceTypes.ECHO), 5)


func test_new_tricks_are_announced_once_per_set() -> void:
	assert_gt(_generator.get_level(6).new_tricks, 4)
	assert_eq(_generator.get_level(7).new_tricks, 0)

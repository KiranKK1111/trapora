extends GutTest
## Every ruler can be beaten without any power, and none of them can be ignored.

const RULERS: Array[StringName] = [PieceTypes.OWL, PieceTypes.KETTLE, PieceTypes.JESTER, PieceTypes.BOSS]
const LIMIT: int = 60 * 100

var _config: PlayerMotionConfig = LevelFixtures.motion()


func _fight(ruler: StringName, difficulty: int, haste: int) -> void:
	var label: String = "%s at %d" % [ruler, difficulty + haste]
	var level: LevelDefinition = RiftBuilder.build_arena(ruler, difficulty, haste)
	assert_eq(LevelStructureValidator.new().check(level).size(), 0, label)
	var simulation := LevelSimulation.new(level, _config)
	simulation.food_enabled = false
	var fighter := RulerFighter.new(level, simulation, _config)
	var events: Array[StringName] = []
	var steps: int = 0
	while steps < LIMIT and not simulation.is_dead() and not events.has(&"rift_won"):
		simulation.step(fighter.poll())
		steps += 1
		if fighter.boss.event != &"":
			events.append(fighter.boss.event)
	assert_eq(simulation.cause, &"", "%s after %d steps" % [label, steps])
	assert_eq(events.count(&"boss_hurt"), 2, label)
	assert_eq(events.count(&"boss_down"), 1, label)
	assert_true(events.has(&"rift_won"), label)
	gut.p("%s: beaten after %.0f seconds" % [label, steps / 60.0])


func test_the_owl_can_be_beaten() -> void:
	_fight(PieceTypes.OWL, 60, 0)
	_fight(PieceTypes.OWL, 100, 32)


func test_the_kettle_can_be_beaten() -> void:
	_fight(PieceTypes.KETTLE, 60, 0)
	_fight(PieceTypes.KETTLE, 100, 32)


func test_the_jester_can_be_beaten() -> void:
	_fight(PieceTypes.JESTER, 60, 0)
	_fight(PieceTypes.JESTER, 100, 32)


func test_nobody_can_wait_until_a_ruler_goes_away() -> void:
	for ruler: StringName in RULERS:
		var simulation := LevelSimulation.new(RiftBuilder.build_arena(ruler, 60), _config)
		simulation.food_enabled = false
		for index: int in 60 * 25:
			if not simulation.is_dead():
				simulation.step(PlayerIntent.new(0.0))
		assert_eq(simulation.cause, LevelSimulation.CAUSE_PIECE, ruler)

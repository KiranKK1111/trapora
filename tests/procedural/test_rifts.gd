extends GutTest
## The worlds behind the rifts: each can be survived, and each kills whoever does nothing.

var _config: PlayerMotionConfig = LevelFixtures.motion()


func test_every_rift_can_be_escaped_even_the_second_time() -> void:
	var finder := RouteFinder.new(_config)
	for kind: RiftBuilder.Kind in [RiftBuilder.Kind.HOLLOW, RiftBuilder.Kind.FURNACE, RiftBuilder.Kind.GRINDER]:
		for difficulty: int in [8, 50, 100]:
			var label: String = "rift %d at %d" % [kind, difficulty]
			var level: LevelDefinition = RiftBuilder.build(kind, SeededRandom.new(difficulty + 5), difficulty)
			assert_eq(LevelStructureValidator.new().check(level).size(), 0, label)
			assert_eq(level.get_lap_count(), 1, label)
			assert_true(finder.find(level).is_found, label)
			assert_true(finder.find(level, RouteFinder.DEFAULT_EXPANSIONS, true).is_found, label + " again")


func test_nobody_can_wait_in_a_chase_or_in_the_fire() -> void:
	for kind: RiftBuilder.Kind in [RiftBuilder.Kind.HOLLOW, RiftBuilder.Kind.FURNACE, RiftBuilder.Kind.GRINDER]:
		var level: LevelDefinition = RiftBuilder.build(kind, SeededRandom.new(4), 30)
		var simulation := LevelSimulation.new(level, _config)
		var limit: float = 900.0 if kind == RiftBuilder.Kind.FURNACE else 400.0
		for index: int in 60 * 20:
			if not simulation.is_dead():
				simulation.step(PlayerIntent.new(1.0 if simulation.probe.feet.x < limit and simulation.probe.on_floor else 0.0))
		assert_true(simulation.is_dead(), "rift %d" % kind)


func test_the_grand_grump_can_be_beaten_and_gets_angrier() -> void:
	for difficulty: int in [0, 100]:
		var level: LevelDefinition = RiftBuilder.build(RiftBuilder.Kind.THRONE, SeededRandom.new(1), difficulty)
		assert_eq(LevelStructureValidator.new().check(level).size(), 0)
		var simulation := LevelSimulation.new(level, _config)
		simulation.food_enabled = false
		var fighter := GrumpFighter.new(level, simulation)
		var events: Array[StringName] = []
		for index: int in 60 * 60:
			simulation.step(fighter.poll())
			if fighter.boss.event != &"":
				events.append(fighter.boss.event)
				fighter.boss.event = &""
			if simulation.is_dead() or events.has(&"rift_won"):
				break
		assert_eq(simulation.cause, &"", "difficulty %d" % difficulty)
		assert_eq(events.count(&"boss_hurt"), BossModel.HEALTH - 1)
		assert_eq(events.count(&"boss_down"), 1)
		assert_true(events.has(&"rift_won"))
		assert_true(events.has(&"boss_crash"), "the second round is a charge")


func test_the_grand_grump_is_dangerous_unless_he_is_dizzy() -> void:
	var level: LevelDefinition = RiftBuilder.build(RiftBuilder.Kind.THRONE, SeededRandom.new(1), 50)
	var simulation := LevelSimulation.new(level, _config)
	simulation.food_enabled = false
	for index: int in 60 * 15:
		if not simulation.is_dead():
			simulation.step(PlayerIntent.new())
	assert_eq(simulation.cause, LevelSimulation.CAUSE_PIECE)


## A long passage once jumped over the place that was meant for a rift, and another time there were two.
func test_a_level_has_as_many_rifts_and_clocks_as_planned() -> void:
	var generator := LevelGenerator.new(12345, _config)
	assert_eq(generator.get_level(1).rifts.size(), 1, "the very first level has one")
	assert_eq(generator.get_level(2).rifts.size(), 2, "and the others two")
	for number: int in [1, 2, 3, 9]:
		var level: LevelDefinition = generator.get_level(number)
		var counts: Dictionary[StringName, int] = {}
		for piece: PieceSpec in level.pieces:
			counts[piece.type] = counts.get(piece.type, 0) + 1
		assert_eq(counts.get(PieceTypes.VORTEX, 0) as int, level.rifts.size(), "level %d" % number)
		assert_lt(counts.get(PieceTypes.REWINDER, 0) as int, 2, "level %d" % number)
		assert_gt(counts.get(PieceTypes.FOOD, 0) as int, level.get_lap_count(), "level %d has food in every lap, and a star" % number)
		assert_gt(counts.get(PieceTypes.BOUNTY, 0) as int, level.get_lap_count() - 2, "level %d" % number)

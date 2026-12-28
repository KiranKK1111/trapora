extends GutTest
## The wood at night and the flooded cave, and the wheel that hunts elsewhere.

const KINDS: Array[RiftBuilder.Kind] = [RiftBuilder.Kind.FOREST, RiftBuilder.Kind.SUNKEN]

var _config: PlayerMotionConfig = LevelFixtures.motion()


func test_both_can_be_escaped_even_the_second_time() -> void:
	var finder := RouteFinder.new(_config)
	for kind: RiftBuilder.Kind in KINDS:
		for difficulty: int in [8, 50]:
			var label: String = "rift %d at %d" % [kind, difficulty]
			var level: LevelDefinition = RiftBuilder.build(kind, SeededRandom.new(difficulty + 5), difficulty)
			assert_eq(LevelStructureValidator.new().check(level).size(), 0, label)
			assert_true(finder.find(level).is_found, label)
			assert_true(finder.find(level, RouteFinder.DEFAULT_EXPANSIONS, true).is_found, label + " again")


func test_nothing_follows_the_hero_there() -> void:
	for kind: RiftBuilder.Kind in KINDS:
		var level: LevelDefinition = RiftBuilder.build(kind, SeededRandom.new(4), 30)
		assert_false(level.pieces.any(func(spec: PieceSpec) -> bool: return spec.type == PieceTypes.DOOM), "rift %d" % kind)
		assert_gt(level.pieces.size(), 8, "rift %d is dangerous enough by itself" % kind)


func test_only_the_wheel_of_an_engine_hunts() -> void:
	for kind: RiftBuilder.Kind in [RiftBuilder.Kind.HOLLOW, RiftBuilder.Kind.GRINDER]:
		var simulation := LevelSimulation.new(RiftBuilder.build(kind, SeededRandom.new(4), 30), _config)
		var hunters: Array[PieceModel] = simulation.pieces.models.filter(func(model: PieceModel) -> bool: return model is DoomModel)
		assert_eq(hunters.size(), 1)
		var hunter: DoomModel = hunters[0]
		assert_eq(hunter.spec.variant, DoomModel.WHEEL)
		simulation.probe.feet = Vector2(hunter.spec.reach + 30.0, 800.0)
		hunter.step(simulation.probe, 1.0 / 60.0)
		assert_eq(hunter.event, &"doom", "rift %d wakes" % kind)
		for index: int in 60 * 12:
			hunter.step(simulation.probe, 1.0 / 60.0)
		assert_almost_eq(hunter.edge, simulation.probe.feet.x + DoomModel.HOLD, 2.0, "it comes, and stays on whoever waits")
		assert_true(hunter.overlaps(simulation.probe.get_rect()), "rift %d" % kind)


func test_the_wheel_only_hunts_over_ground_it_can_roll_on() -> void:
	# A wheel of five cells bridges a gap of three, and rolls up a step that is lower than its hub.
	for kind: RiftBuilder.Kind in [RiftBuilder.Kind.HOLLOW, RiftBuilder.Kind.GRINDER]:
		for difficulty: int in [5, 50, 100]:
			for seed_: int in [1, 2, 3, 4]:
				var level: LevelDefinition = RiftBuilder.build(kind, SeededRandom.new(seed_), difficulty)
				var ground: PackedFloat32Array = LevelAssembler.find_ground(level)
				var label: String = "rift %d at %d, seed %d" % [kind, difficulty, seed_]
				var open: int = 0
				var widest: int = 0
				var before: float = INF
				var highest_step: float = 0.0
				for column: int in ground.size():
					if is_finite(ground[column]):
						if is_finite(before):
							highest_step = maxf(highest_step, before - ground[column])
						before = ground[column]
						open = 0
					else:
						open += 1
						widest = maxi(widest, open)
				assert_lte(widest, 3, label + ": no gap is wider than the wheel can bridge")
				assert_lte(highest_step, 2.0 * Playfield.CELL, label + ": no step up is higher than it can roll over")
				assert_false(level.platforms.any(func(platform: PlatformSpec) -> bool: return platform.cells.end.y < Playfield.ROWS), label + ": nothing floats")


func test_the_cave_is_full_of_water_and_the_wood_is_dry() -> void:
	var cave: LevelDefinition = RiftBuilder.build(RiftBuilder.Kind.SUNKEN, SeededRandom.new(3), 40)
	var simulation := LevelSimulation.new(cave, _config)
	simulation.step(PlayerIntent.new())
	assert_true(simulation.probe.in_water)
	assert_true(RiftBuilder.build(RiftBuilder.Kind.FOREST, SeededRandom.new(3), 40).waters.is_empty())

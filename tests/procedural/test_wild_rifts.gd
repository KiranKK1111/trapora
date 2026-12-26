extends GutTest
## The wood with the walking trees and the flooded cave.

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


func test_something_hunts_whoever_waits() -> void:
	for kind: RiftBuilder.Kind in KINDS:
		var simulation := LevelSimulation.new(RiftBuilder.build(kind, SeededRandom.new(4), 30), _config)
		var hunters: Array[PieceModel] = simulation.pieces.models.filter(func(model: PieceModel) -> bool: return model is DoomModel)
		assert_eq(hunters.size(), 1)
		var hunter: DoomModel = hunters[0]
		var edge: float = hunter.edge
		simulation.probe.feet = Vector2(hunter.spec.reach + 30.0, 800.0)
		hunter.step(simulation.probe, 1.0 / 60.0)
		assert_eq(hunter.event, &"doom", "rift %d wakes" % kind)
		for index: int in 60 * 12:
			hunter.step(simulation.probe, 1.0 / 60.0)
		assert_gt(hunter.edge, edge + 900.0)
		assert_true(hunter.overlaps(simulation.probe.get_rect()), "rift %d" % kind)


func test_the_cave_is_full_of_water_and_the_wood_is_dry() -> void:
	var cave: LevelDefinition = RiftBuilder.build(RiftBuilder.Kind.SUNKEN, SeededRandom.new(3), 40)
	var simulation := LevelSimulation.new(cave, _config)
	simulation.step(PlayerIntent.new())
	assert_true(simulation.probe.in_water)
	assert_true(RiftBuilder.build(RiftBuilder.Kind.FOREST, SeededRandom.new(3), 40).waters.is_empty())

extends GutTest
## Water: diving in, strokes, walking on the ground below, and getting out again.

const SHORE_Y: float = 420.0
const SEA := Rect2i(10, 7, 20, 11)

var _level: LevelDefinition
var _simulation: LevelSimulation


func before_each() -> void:
	_level = LevelFixtures.flat(40)
	_level.platforms = [LevelFixtures.platform(&"west", Rect2i(0, 7, 10, 11)), LevelFixtures.platform(&"bed", Rect2i(10, 14, 20, 4)),
		LevelFixtures.platform(&"east", Rect2i(30, 7, 10, 11))]
	_level.spawn = Vector2i(3, 6)
	_level.exit = Vector2i(37, 6)
	_level.waters = [SEA]


func _start(feet: Vector2) -> void:
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())
	_simulation.place(feet)


func _run(steps: int, axis: float = 0.0, holds: bool = false) -> void:
	for index: int in steps:
		_simulation.step(PlayerIntent.new(axis, false, holds))


func test_level_with_a_sea_is_valid_and_can_be_crossed() -> void:
	assert_eq(LevelStructureValidator.new().check(_level).size(), 0)
	assert_true(RouteFinder.new(LevelFixtures.motion()).find(_level).is_found)


func test_water_without_a_shore_would_run_out() -> void:
	_level.waters = [Rect2i(8, 5, 20, 13)]
	var problems: Array[LevelIssue] = LevelStructureValidator.new().check(_level)
	assert_true(problems.any(func(issue: LevelIssue) -> bool: return issue.code == LevelStructureValidator.LEAKING))


func test_running_off_the_shore_becomes_swimming() -> void:
	_start(Vector2(500.0, SHORE_Y))
	assert_false(_simulation.probe.in_water)
	var events: Array[StringName] = []
	for index: int in 90:
		_simulation.step(PlayerIntent.new(1.0))
		if _simulation.water_event != &"":
			events.append(_simulation.water_event)
	assert_eq(events, [LevelSimulation.EVENT_SPLASH] as Array[StringName])
	assert_true(_simulation.probe.in_water)
	assert_false(_simulation.is_dead(), "water is not a pit")


func test_strokes_lead_up_and_doing_nothing_leads_down() -> void:
	_start(Vector2(1000.0, 700.0))
	_run(5)
	var before: float = _simulation.probe.feet.y
	_simulation.step(PlayerIntent.new(0.0, true, true))
	_run(20)
	assert_lt(_simulation.probe.feet.y, before - 30.0)
	_run(240)
	assert_almost_eq(_simulation.probe.feet.y, 840.0, 2.0, "it sinks to the ground")
	assert_true(_simulation.probe.on_floor)


func test_the_bed_can_be_walked_on_but_swimming_is_faster() -> void:
	_start(Vector2(800.0, 840.0))
	_run(60, 1.0)
	var walked: float = _simulation.probe.feet.x - 800.0
	assert_true(_simulation.probe.on_floor)
	_start(Vector2(800.0, 700.0))
	_run(60, 1.0, true)
	assert_gt(walked, 100.0)
	assert_gt(_simulation.probe.feet.x - 800.0, walked)


func test_a_leap_from_the_surface_reaches_the_shore() -> void:
	_start(Vector2(1500.0, 600.0))
	var leaves: int = 0
	for index: int in 240:
		var is_against_the_shore: bool = _simulation.probe.feet.x > 1765.0
		_simulation.step(PlayerIntent.new(1.0, index % 30 == 0, not is_against_the_shore or index % 30 < 25))
		if _simulation.water_event == LevelSimulation.EVENT_LEAVE:
			leaves += 1
	assert_gt(leaves, 0)
	assert_gt(_simulation.probe.feet.x, 1800.0)
	assert_false(_simulation.probe.in_water)


func test_running_and_jumping_on_land_did_not_change() -> void:
	_start(Vector2(100.0, SHORE_Y))
	var dry: LevelDefinition = LevelFixtures.flat(40)
	var other := LevelSimulation.new(dry, LevelFixtures.motion())
	other.place(Vector2(100.0, 840.0))
	for index: int in 60:
		var intent := PlayerIntent.new(1.0, index == 10, index < 30)
		_simulation.step(intent)
		other.step(intent)
	assert_almost_eq(_simulation.probe.feet.x, other.probe.feet.x, 0.01)
	assert_almost_eq(_simulation.probe.feet.y - SHORE_Y, other.probe.feet.y - 840.0, 0.01)

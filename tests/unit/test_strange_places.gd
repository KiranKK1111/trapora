extends GutTest
## The rules of doors, belts, shadows, balloons, cakes, falling things, statues, ghosts and lightning.

const FLOOR_Y: float = 840.0

var _level: LevelDefinition
var _simulation: LevelSimulation
var _events: Array[StringName] = []


func before_each() -> void:
	_level = LevelFixtures.flat(80)


func _start(piece: PieceSpec, column: float, height: float = 0.0) -> PieceModel:
	_level.pieces = [piece]
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())
	_simulation.place(Vector2(column * Playfield.CELL, FLOOR_Y - height))
	_events.clear()
	return _simulation.pieces.models[0]


func _run(axis: float, steps: int) -> void:
	for index: int in steps:
		if _simulation.is_dead():
			return
		_simulation.step(PlayerIntent.new(axis))
		if _simulation.pieces.models[0].event != &"":
			_events.append(_simulation.pieces.models[0].event)
			_simulation.pieces.models[0].event = &""


func _column() -> float:
	return _simulation.probe.feet.x / Playfield.CELL


func _dig(from: int, width: int) -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, from, 4)), LevelFixtures.platform(&"right", Rect2i(from + width, 14, 80 - from - width, 4))]


func test_a_door_leads_to_another_place() -> void:
	_start(PieceSpec.create(PieceTypes.PORTAL, Rect2i(12, 12, 1, 2), Vector2i(30, 0)), 9.0)
	_run(1.0, 60)
	assert_eq(_events.count(&"portal"), 1)
	assert_gt(_column(), 42.0)


func test_a_belt_carries_whoever_stands_on_it() -> void:
	_dig(10, 10)
	_start(PieceSpec.create(PieceTypes.BELT, Rect2i(10, 14, 10, 1), Vector2i(1, 0), 20), 12.0)
	_run(0.0, 30)
	assert_almost_eq(_column(), 12.0 + 200.0 * 0.5 / Playfield.CELL, 0.3)


func test_a_belt_changes_its_mind_in_the_middle() -> void:
	_dig(10, 10)
	_start(PieceSpec.create(PieceTypes.BELT, Rect2i(10, 14, 10, 1), Vector2i(1, 0), 20, 0, BeltModel.TURNS), 13.0)
	_run(0.0, 240)
	assert_eq(_events, [&"belt_turn"] as Array[StringName])
	assert_true(_column() < 10.5 or _simulation.is_dead(), "carried back where it came from")


func test_ice_does_not_let_go() -> void:
	_dig(10, 30)
	_start(PieceSpec.create(PieceTypes.BELT, Rect2i(10, 14, 30, 1), Vector2i.ZERO, 0, 0, BeltModel.ICE), 12.0)
	_run(1.0, 60)
	var let_go: float = _column()
	_run(0.0, 60)
	var slid: float = _column() - let_go
	_level = LevelFixtures.flat(80)
	_start(PieceSpec.create(PieceTypes.SIGN, Rect2i(70, 13, 1, 1)), 12.0)
	_run(1.0, 60)
	let_go = _column()
	_run(0.0, 60)
	assert_gt(slid, _column() - let_go + 0.8)


func test_a_shadow_catches_only_those_who_stand_still() -> void:
	var piece: PieceSpec = PieceSpec.create(PieceTypes.ECHO, Rect2i(10, 0, 50, 14))
	_start(piece, 8.0)
	_run(1.0, 60 * 9)
	assert_false(_simulation.is_dead(), "running on is safe")
	assert_eq(_events, [&"echo", &"poof"] as Array[StringName])
	_start(piece, 8.0)
	_run(1.0, 90)
	_run(0.0, 180)
	assert_true(_simulation.is_dead())


func test_a_balloon_lifts_and_bursts() -> void:
	_dig(10, 10)
	_start(PieceSpec.create(PieceTypes.BUOY, Rect2i(12, 13, 2, 1), Vector2i(0, -5)), 13.0, 60.0)
	var highest: float = FLOOR_Y
	for index: int in 200:
		_run(0.0, 1)
		highest = minf(highest, _simulation.probe.feet.y)
	assert_lt(highest, FLOOR_Y - 280.0)
	assert_true(_events.has(&"lift"))
	assert_true(_events.has(&"pop"))


func test_quicksand_swallows_those_who_stay_and_not_those_who_jump() -> void:
	_dig(10, 10)
	_start(PieceSpec.create(PieceTypes.BUOY, Rect2i(10, 14, 10, 1), Vector2i(0, 2), 0, 0, BuoyModel.SAND), 13.0)
	_run(0.0, 40)
	assert_gt(_simulation.probe.feet.y, FLOOR_Y + 30.0)
	assert_false(_simulation.is_dead())
	_run(0.0, 240)
	assert_true(_simulation.is_dead())


func test_a_cake_explodes_unless_it_is_a_party() -> void:
	for variant: StringName in [&"", CakeModel.PARTY] as Array[StringName]:
		_start(PieceSpec.create(PieceTypes.CAKE, Rect2i(12, 13, 1, 1), Vector2i.ZERO, 9, 0, variant, 200), 10.5)
		_run(0.0, 90)
		assert_true(_events.has(&"fuse"))
		assert_eq(_simulation.is_dead(), variant == &"")
	_start(PieceSpec.create(PieceTypes.CAKE, Rect2i(12, 13, 1, 1), Vector2i.ZERO, 9, 0, &"", 200), 10.5)
	_run(1.0, 90)
	assert_false(_simulation.is_dead(), "there is time to run past it")


func test_something_heavy_falls_where_the_player_will_be() -> void:
	var piece: PieceSpec = PieceSpec.create(PieceTypes.PIANO, Rect2i(6, 0, 60, 14), Vector2i.ZERO, 12, 2)
	_start(piece, 8.0)
	_run(1.0, 60 * 5)
	assert_true(_simulation.is_dead(), "running straight on is no help")
	_start(piece, 8.0)
	for index: int in 60 * 6:
		var state: PianoModel.State = (_simulation.pieces.models[0] as PianoModel).state
		_run(-1.0 if state == PianoModel.State.AIMING or state == PianoModel.State.FALLING else 1.0, 1)
	assert_false(_simulation.is_dead(), "turning around in the last moment is")
	assert_eq(_events.count(&"piano"), 2)


func test_a_statue_sees_only_what_moves() -> void:
	var piece: PieceSpec = PieceSpec.create(PieceTypes.WATCHER, Rect2i(12, 11, 2, 3), Vector2i.ZERO, 30, 0, &"", 600)
	_start(piece, 8.0)
	_run(0.0, 60 * 7)
	assert_false(_simulation.is_dead())
	assert_true(_events.has(&"gaze"), "it gives a warning")
	for index: int in 60 * 4:
		_run(1.0 if index % 20 < 10 else -1.0, 1)
	assert_true(_simulation.is_dead())


func test_a_ghost_comes_only_from_behind() -> void:
	var piece: PieceSpec = PieceSpec.create(PieceTypes.GHOST, Rect2i(4, 8, 60, 6), Vector2i.ZERO, 0, 20)
	var ghost: GhostModel = _start(piece, 22.0)
	_run(-1.0, 10)
	var seen_at: float = ghost.rect.position.x
	_run(0.0, 90)
	assert_true(ghost.is_shy)
	assert_almost_eq(ghost.rect.position.x, seen_at, 0.1)
	_run(1.0, 5)
	_run(0.0, 90)
	assert_gt(ghost.rect.position.x, seen_at + 200.0)
	_run(0.0, 240)
	assert_true(_simulation.is_dead())


func test_lightning_warns_before_it_strikes() -> void:
	var bolt: BoltModel = _start(PieceSpec.create(PieceTypes.BOLT, Rect2i(12, 0, 1, 14), Vector2i.ZERO, 20), 12.5)
	var warning: float = 0.0
	while not _simulation.is_dead() and _events.size() < 5:
		warning = maxf(warning, bolt.get_warning())
		_run(0.0, 1)
	assert_gt(warning, 0.9)
	assert_eq(_events, [&"strike"] as Array[StringName])
	assert_true(_simulation.is_dead())


func test_an_unseen_bridge_carries_those_who_believe() -> void:
	_dig(10, 10)
	_start(PieceSpec.create(PieceTypes.FAITH, Rect2i(10, 14, 10, 1)), 8.0)
	_run(1.0, 160)
	assert_false(_simulation.is_dead())
	assert_gt(_column(), 20.0)
	assert_eq(_events, [&"twinkle"] as Array[StringName])

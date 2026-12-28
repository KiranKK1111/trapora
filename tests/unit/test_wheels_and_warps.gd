extends GutTest
## The rules of wheels, spring plates, hidden treasures, magicians and clocks.

const FLOOR_Y: float = 840.0

var _level: LevelDefinition
var _simulation: LevelSimulation
## Everything the first piece reported since the start.
var _events: Array[StringName] = []


func before_each() -> void:
	_level = LevelFixtures.flat(80)


func _start(piece: PieceSpec, column: float) -> PieceModel:
	_level.pieces = [piece]
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())
	_simulation.place(Vector2(column * Playfield.CELL, FLOOR_Y))
	_events.clear()
	return _simulation.pieces.models[0]


func _step(axis: float, jumps: bool = false) -> void:
	if _simulation.is_dead():
		return
	_simulation.step(PlayerIntent.new(axis, jumps, true))
	var model: PieceModel = _simulation.pieces.models[0]
	if model.event != &"":
		_events.append(model.event)
		model.event = &""


func _run(axis: float, steps: int) -> void:
	for index: int in steps:
		_step(axis)


func _column() -> float:
	return _simulation.probe.feet.x / Playfield.CELL


## Ground on both sides of a pit.
func _dig(from: int, width: int) -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, from, 4)),
		LevelFixtures.platform(&"right", Rect2i(from + width, 14, 80 - from - width, 4))]


func test_wheel_grows_while_it_chases_and_never_catches_a_runner() -> void:
	var wheel: WheelModel = _start(PieceSpec.create(PieceTypes.WHEEL, Rect2i(5, 13, 30, 1), Vector2i(1, 0), 0, 0, &"", 260), 9.0)
	var widest: float = 0.0
	for index: int in 60 * 7:
		_step(1.0)
		widest = maxf(widest, wheel.rect.size.x)
	assert_false(_simulation.is_dead())
	assert_eq(widest, WheelModel.CHASE_SIZES[-1])
	assert_eq(_events, [&"roll_in", &"puff_up", &"puff_up", &"puff_up", &"burst"] as Array[StringName])


func test_wheel_crushes_whoever_waits() -> void:
	_start(PieceSpec.create(PieceTypes.WHEEL, Rect2i(5, 13, 30, 1), Vector2i(1, 0), 0, 0, &"", 260), 9.0)
	_run(1.0, 30)
	_run(0.0, 240)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)


func test_wheel_from_the_front_must_be_jumped_late_or_run_under() -> void:
	for variant: StringName in [&"", WheelModel.HOP]:
		var wheel: WheelModel = _start(PieceSpec.create(PieceTypes.WHEEL, Rect2i(10, 13, 18, 1), Vector2i(-1, 0), 0, 0, variant, 60), 9.0)
		var has_jumped: bool = false
		for index: int in 330:
			var gap: float = wheel.rect.position.x - _simulation.probe.feet.x
			var jumps: bool = variant == &"" and not has_jumped and wheel.state == WheelModel.State.ROLLING and gap < 130.0
			has_jumped = has_jumped or jumps
			_step(1.0, jumps)
		assert_eq(_simulation.cause, &"", "variant '%s'" % variant)
		assert_true(_events.has(&"puff_up"))
		_start(PieceSpec.create(PieceTypes.WHEEL, Rect2i(10, 13, 18, 1), Vector2i(-1, 0), 0, 0, variant, 60), 9.0)
		_run(1.0, 30)
		_run(0.0, 330)
		assert_true(_simulation.is_dead(), "variant '%s' against somebody who stands still" % variant)


func test_spring_plate_makes_a_jump_possible_that_nobody_could_do() -> void:
	_dig(12, 9)
	var plate := PieceSpec.create(PieceTypes.LAUNCHER, Rect2i(9, 13, 2, 1))
	_start(plate, 6.0)
	_run(1.0, 130)
	assert_false(_simulation.is_dead())
	assert_gt(_column(), 21.0)
	assert_eq(_events, [&"load", &"launch"] as Array[StringName])
	_start(plate, 11.6)
	_step(1.0, true)
	_run(1.0, 90)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_FALL, "without it the pit is too wide")


func test_wrong_plate_throws_back_and_the_high_one_straight_up() -> void:
	_start(PieceSpec.create(PieceTypes.LAUNCHER, Rect2i(19, 13, 2, 1), Vector2i.ZERO, 0, 0, LauncherModel.BACK), 17.0)
	while _events.size() < 2:
		_step(1.0)
	_run(0.0, 60)
	assert_lt(_column(), 17.0)
	_start(PieceSpec.create(PieceTypes.LAUNCHER, Rect2i(19, 13, 2, 1), Vector2i.ZERO, 0, 0, LauncherModel.HIGH), 20.0)
	var highest: float = FLOOR_Y
	for index: int in 90:
		_step(0.0)
		highest = minf(highest, _simulation.probe.feet.y)
	assert_lt(highest, FLOOR_Y - 420.0, "more than twice as high as a jump")
	assert_almost_eq(_column(), 20.0, 0.05)


func test_treasure_shows_itself_only_to_somebody_who_jumps_there() -> void:
	var chest: BountyModel = _start(PieceSpec.create(PieceTypes.BOUNTY, Rect2i(12, 13, 2, 1)), 8.0)
	_run(1.0, 90)
	assert_eq(chest.state, BountyModel.State.HIDDEN, "nobody noticed it")
	_start(PieceSpec.create(PieceTypes.BOUNTY, Rect2i(12, 13, 2, 1)), 13.0)
	_step(0.0, true)
	_run(0.0, 80)
	assert_eq(_events, [&"bounty_show", &"bounty"] as Array[StringName])
	assert_eq((_simulation.pieces.models[0] as BountyModel).reward, BountyModel.FOUND)


func test_treasure_with_legs_runs_away_and_digs_itself_in() -> void:
	var chest: BountyModel = _start(PieceSpec.create(PieceTypes.BOUNTY, Rect2i(12, 13, 16, 1), Vector2i.ZERO, 0, 0, BountyModel.LIVELY), 18.0)
	for index: int in 60 * 12:
		_step(0.0)
		_simulation.probe.feet.x = chest.rect.get_center().x - 120.0
		if chest.state == BountyModel.State.GONE:
			break
	assert_eq(chest.leaps, BountyModel.LEAPS)
	assert_true(_events.has(&"run_away") and _events.has(&"vanish"))


func test_magician_trades_places_with_the_player() -> void:
	_dig(14, 10)
	var magician: SwapperModel = _start(PieceSpec.create(PieceTypes.SWAPPER, Rect2i(26, 12, 1, 2), Vector2i(-16, 0), 4), 8.0)
	_run(1.0, 20)
	_run(0.0, 20)
	assert_true(_events.has(&"chant"))
	var before: float = _column()
	_run(0.0, 20)
	assert_eq(_events, [&"chant", &"swap"] as Array[StringName])
	assert_almost_eq(_column(), 26.5, 0.1, "the player is where he was")
	assert_almost_eq(magician.rect.get_center().x / Playfield.CELL, before, 0.1, "and he is where the player was")
	_run(0.0, 120)
	assert_eq(_events[-1], &"poof")


func test_clock_sends_back_whoever_it_touches() -> void:
	var clock := PieceSpec.create(PieceTypes.REWINDER, Rect2i(20, 13, 1, 1), Vector2i(-14, 0), 0, 0, &"", 400)
	_start(clock, 12.0)
	_run(1.0, 200)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_REWIND)
	var model: RewinderModel = _start(clock, 12.0)
	var has_jumped: bool = false
	for index: int in 200:
		var jumps: bool = not has_jumped and model.state == RewinderModel.State.DASHING and model.rect.position.x - _simulation.probe.feet.x < 150.0
		has_jumped = has_jumped or jumps
		_step(1.0, jumps)
	assert_eq(_simulation.cause, &"", "a jump saves the day")


func test_level_can_be_played_over_and_over_without_leaving_traces() -> void:
	var plate := PieceSpec.create(PieceTypes.WHEEL, Rect2i(5, 13, 30, 1), Vector2i(1, 0), 0, 0, &"", 260)
	var wheel: WheelModel = _start(plate, 9.0)
	_run(1.0, 120)
	_simulation.place(Vector2(9.0 * Playfield.CELL, FLOOR_Y))
	assert_eq(wheel.state, WheelModel.State.WAITING)
	assert_eq(wheel.rect.size.x, WheelModel.SMALL)


func test_what_hunts_does_not_run_past_its_prey() -> void:
	var doom: DoomModel = PieceTypes.create_model(PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, 18), Vector2i(200, 0), 320, 0, DoomModel.WHEEL, 60))
	doom.reset()
	var player := PlayerProbe.new()
	player.feet = Vector2(1500.0, 840.0)
	for index: int in 60 * 12:
		doom.step(player, LevelSimulation.DELTA)
	assert_true(doom.overlaps(player.get_rect()))
	assert_lte(doom.edge, player.feet.x + DoomModel.HOLD)
	# Whoever runs on leaves it behind.
	for index: int in 60:
		player.feet.x += 420.0 * LevelSimulation.DELTA
		doom.step(player, LevelSimulation.DELTA)
	assert_false(doom.overlaps(player.get_rect()))

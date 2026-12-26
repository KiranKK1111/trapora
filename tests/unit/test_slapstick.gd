extends GutTest
## The rules of everything that throws, carries, strikes or lies.

const FLOOR_Y: float = 840.0

var _level: LevelDefinition
var _simulation: LevelSimulation
## Everything the first piece reported since the start.
var _events: Array[StringName] = []


func before_each() -> void:
	_level = LevelFixtures.flat(60)


func _start(piece: PieceSpec, column: float) -> PieceModel:
	_level.pieces = [piece]
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())
	_simulation.place(Vector2(column * Playfield.CELL, FLOOR_Y))
	_events.clear()
	return _simulation.pieces.models[0]


func _run(axis: float, steps: int) -> void:
	for index: int in steps:
		if _simulation.is_dead():
			return
		_simulation.step(PlayerIntent.new(axis))
		if _simulation.pieces.models[0].event != &"":
			_events.append(_simulation.pieces.models[0].event)


func _column() -> float:
	return _simulation.probe.feet.x / Playfield.CELL


## Ground on both sides of a pit from column 10 on.
func _dig(width: int) -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 10, 4)), LevelFixtures.platform(&"right", Rect2i(10 + width, 14, 50 - width, 4))]


func test_glove_throws_the_player_back_once() -> void:
	var door: PuncherModel = _start(PieceSpec.create(PieceTypes.PUNCHER, Rect2i(20, 12, 1, 2), Vector2i(-2, 0), 0, 0, &"", 100), 15.0)
	var farthest: float = 0.0
	var thrown_to: float = 100.0
	for index: int in 240:
		_run(1.0, 1)
		farthest = maxf(farthest, _column()) if _events.is_empty() else farthest
		if _events.has(&"punch"):
			thrown_to = minf(thrown_to, _column())
	assert_eq(_events, [&"punch"] as Array[StringName])
	assert_lt(thrown_to, farthest - 3.0, "far back, although the player runs forward")
	assert_eq(door.state, PuncherModel.State.LIMP)
	assert_gt(_column(), 22.0, "after that the way is free")
	assert_false(_simulation.is_dead())


func test_late_glove_lets_the_player_pass_and_pushes_forward() -> void:
	_start(PieceSpec.create(PieceTypes.PUNCHER, Rect2i(20, 12, 1, 2), Vector2i(3, 0), 0, 0, PuncherModel.LATE, 60), 15.0)
	var fastest: float = 0.0
	for index: int in 120:
		_run(1.0, 1)
		fastest = maxf(fastest, _simulation.probe.velocity.x)
	assert_eq(fastest, PuncherModel.KICK)


func test_sneeze_carries_across_a_pit_nobody_can_jump() -> void:
	_dig(8)
	var creature := PieceSpec.create(PieceTypes.SNEEZER, Rect2i(5, 12, 2, 2), Vector2i(4, 0))
	for column: float in [7.0, 8.2, 9.7]:
		for axis: float in [0.0, 1.0]:
			_start(creature, column)
			_run(0.0, 40)
			assert_false(_events.has(&"sneeze"), "it takes its time")
			_run(0.0, 20)
			_run(axis, 90)
			assert_false(_simulation.is_dead(), "from column %s with axis %s" % [column, axis])
			assert_gt(_column(), 18.0)
	_start(creature, 9.4)
	_simulation.step(PlayerIntent.new(1.0, true, true))
	for index: int in 120:
		if not _simulation.is_dead():
			_simulation.step(PlayerIntent.new(1.0, false, true))
	assert_true(_simulation.is_dead(), "a jump is not enough")


func test_hiccup_goes_straight_up_before_the_real_sneeze() -> void:
	_dig(8)
	_start(PieceSpec.create(PieceTypes.SNEEZER, Rect2i(5, 12, 2, 2), Vector2i(4, 0), 0, 0, SneezerModel.HICCUP), 8.0)
	_run(0.0, 80)
	assert_almost_eq(_column(), 8.0, 0.01, "nobody was moved sideways")
	assert_lt(_simulation.probe.feet.y, FLOOR_Y - 60.0)
	_run(0.0, 240)
	assert_gt(_column(), 18.0)


func test_peel_slides_the_player_over_thorns() -> void:
	_level.spikes = [Rect2i(17, 13, 2, 1)]
	_start(PieceSpec.create(PieceTypes.PEEL, Rect2i(15, 13, 1, 1)), 10.0)
	_run(1.0, 90)
	assert_eq(_events, [&"slip"] as Array[StringName], "only once")
	assert_false(_simulation.is_dead())
	assert_gt(_column(), 19.0)


func test_giant_stands_up_and_carries_the_player_across() -> void:
	_dig(15)
	var giant: SleeperModel = _start(PieceSpec.create(PieceTypes.SLEEPER, Rect2i(10, 14, 4, 3), Vector2i(11, 0)), 9.0)
	_run(0.0, 60)
	assert_eq(giant.state, SleeperModel.State.ASLEEP)
	_run(1.0, 22)
	_run(0.0, 60)
	assert_eq(_events[0], &"wake")
	assert_true(_simulation.probe.on_floor, "the player stands on its back")
	assert_almost_eq(_simulation.probe.feet.y, FLOOR_Y - SleeperModel.LIFT, 1.0)
	_run(0.0, 220)
	assert_eq(giant.state, SleeperModel.State.SITTING)
	assert_almost_eq(_simulation.probe.feet.y, FLOOR_Y, 0.5)
	_run(1.0, 40)
	assert_gt(_column(), 25.0)


func test_giant_comes_back_for_a_player_it_forgot() -> void:
	_dig(15)
	var giant: SleeperModel = _start(PieceSpec.create(PieceTypes.SLEEPER, Rect2i(10, 14, 4, 3), Vector2i(11, 0)), 10.4)
	_run(0.0, 3)
	_run(-1.0, 40)
	assert_lt(_column(), 9.0)
	_run(0.0, 700)
	assert_eq(giant.state, SleeperModel.State.ASLEEP)
	assert_eq(giant.rect.position.x, 600.0)


func test_lazy_giant_stops_early_and_sinks() -> void:
	_dig(15)
	_start(PieceSpec.create(PieceTypes.SLEEPER, Rect2i(10, 14, 4, 3), Vector2i(8, 0), 0, 0, SleeperModel.LAZY), 12.0)
	_run(0.0, 600)
	assert_has(_events, &"snore")
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_FALL, "whoever keeps sitting goes down with it")


func test_cloud_strikes_where_it_warned() -> void:
	var cloud: CloudModel = _start(PieceSpec.create(PieceTypes.CLOUD, Rect2i(10, 6, 20, 8), Vector2i.ZERO, 10), 15.0)
	_run(0.0, 50)
	while cloud.state != CloudModel.State.WARNING:
		_run(0.0, 1)
	var aimed_at: float = cloud.rect.get_center().x
	assert_almost_eq(aimed_at, _simulation.probe.feet.x, 2.0)
	var copy := CloudModel.new(cloud.spec)
	copy.copy_state(cloud)
	assert_eq(copy.get_state_key(), cloud.get_state_key())
	_run(1.0, 45)
	assert_false(_simulation.is_dead(), "whoever steps aside is safe")
	assert_eq(_events, [&"grumble", &"crackle", &"zap"] as Array[StringName])
	_start(PieceSpec.create(PieceTypes.CLOUD, Rect2i(10, 6, 20, 8), Vector2i.ZERO, 10), 15.0)
	_run(0.0, 200)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)


func test_kind_cloud_never_hurts() -> void:
	_start(PieceSpec.create(PieceTypes.CLOUD, Rect2i(10, 6, 20, 8), Vector2i.ZERO, 10, 0, CloudModel.KIND), 15.0)
	_run(0.0, 600)
	assert_false(_simulation.is_dead())
	assert_eq(_events[-1], &"rainbow")


func test_joking_stone_stops_above_the_head() -> void:
	_start(PieceSpec.create(PieceTypes.CRUSHER, Rect2i(14, 8, 2, 2), Vector2i(0, 4), 2, 0, PieceTrigger.NEAR, 40), 15.0)
	_run(0.0, 200)
	assert_has(_events, &"boo")
	assert_false(_simulation.is_dead())


func test_prank_lasts_while_the_player_is_there_and_changes_nothing() -> void:
	_start(PieceSpec.create(PieceTypes.PRANK, Rect2i(12, 2, 8, 12), Vector2i.ZERO, 0, 0, PrankModel.FLIP), 9.0)
	var plain := LevelSimulation.new(LevelFixtures.flat(60), LevelFixtures.motion())
	plain.place(_simulation.probe.feet)
	for index: int in 150:
		_run(1.0, 1)
		plain.step(PlayerIntent.new(1.0))
	assert_eq(_events, [&"prank_flip", PrankModel.OVER] as Array[StringName])
	assert_eq(_simulation.probe.feet, plain.probe.feet)
	_run(-1.0, 60)
	assert_eq(_events.size(), 2, "the same joke is not told twice")


func test_teasing_door_also_jumps_back() -> void:
	var door: RunawayDoorModel = _start(PieceSpec.create(PieceTypes.RUNAWAY_DOOR, Rect2i(18, 12, 1, 2), Vector2i(21, 0), 3, 0, RunawayDoorModel.TEASING, 170), 10.0)
	var jumps_back: int = 0
	var last: float = door.rect.position.x
	for index: int in 600:
		_run(1.0 if _column() < 39.0 else 0.0, 1)
		jumps_back += int(door.rect.position.x < last - 0.1 and _events.size() % 2 == 0)
		last = door.rect.position.x
	assert_gt(jumps_back, 20)
	assert_almost_eq(door.rect.position.x, 39.0 * Playfield.CELL, 0.5, "in the end it stands at the real exit")


func test_nobody_kicks_a_rushing_player() -> void:
	_start(PieceSpec.create(PieceTypes.PUNCHER, Rect2i(20, 12, 1, 2), Vector2i(-2, 0), 0, 0, &"", 100), 15.0)
	_simulation.perks.apply(PlayerPerks.STAR)
	for index: int in 60:
		_run(1.0, 1)
		assert_true(_simulation.probe.velocity.x >= 0.0)


func test_every_sign_has_a_text() -> void:
	for passage: Passage in PassageCatalog.create_all():
		var to := LapBuilder.new()
		to.ground(10)
		passage.build(to, SeededRandom.new(3), 50)
		for piece: PieceSpec in to.lap.pieces:
			if piece.type == PieceTypes.SIGN:
				assert_has(SignView.TEXTS, piece.variant)


## Whoever just runs into a new joke has to fall for it.
func test_every_new_passage_surprises_a_careless_player() -> void:
	var expected: Dictionary[GDScript, Array] = {
		GloveDoorPassage: [&"punch"], SneezePassage: [&"sneeze"], BananaPassage: [&"slip"], GiantPassage: [&"wake"],
		StormCloudPassage: [&"zap", &"rainbow", &"grumble"], FakeVictoryPassage: [&"prank_card"],
		LyingSignsPassage: [&"shift", &"boo", &"slam", &"ambush"],
	}
	for script: GDScript in expected:
		var passage: Passage = script.new()
		var to := LapBuilder.new()
		to.ground(8)
		passage.build(to, SeededRandom.new(5), 40)
		to.climb(-Playfield.ROWS)
		to.ground(10)
		var lap: LevelDefinition = to.finish()
		lap.spawn = Vector2i(2, 13)
		var simulation := LevelSimulation.new(lap, LevelFixtures.motion())
		var seen: Array[StringName] = []
		for index: int in 900:
			if simulation.is_dead():
				break
			# Runs and stops at pits, like somebody who looks at the strange things there.
			var ahead: bool = passage is SneezePassage and simulation.probe.feet.x > 14.5 * Playfield.CELL
			simulation.step(PlayerIntent.new(0.0 if ahead else 1.0))
			for model: PieceModel in simulation.pieces.models:
				if model.event != &"":
					seen.append(model.event)
		assert_true(expected[script].any(func(event: StringName) -> bool: return seen.has(event)), "%s: %s" % [script.get_global_name(), seen])

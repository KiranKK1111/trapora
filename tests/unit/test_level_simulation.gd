extends GutTest
## The rules the game runs on.

const LEFT_ONLY: float = -1.0

var _level: LevelDefinition
var _simulation: LevelSimulation


func before_each() -> void:
	_level = LevelFixtures.flat()


func _start() -> void:
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())


func _run(axis: float, steps: int, jump: bool = false) -> void:
	for index: int in steps:
		_simulation.step(PlayerIntent.new(axis, jump and index == 0, jump))


func _feet() -> Vector2:
	return _simulation.probe.feet


func _put(x: float, y: float = 840.0) -> void:
	_simulation.place(Vector2(x, y))


func test_the_probe_has_the_size_of_the_drawn_player() -> void:
	assert_eq(PlayerProbe.SIZE, Vector2(36.0, 50.0))


func test_player_stands_still_without_input() -> void:
	_start()
	var before: Vector2 = _feet()
	_run(0.0, 30)
	assert_eq(_feet(), before)
	assert_true(_simulation.probe.on_floor)


func test_jump_reaches_the_configured_height_and_lands() -> void:
	_start()
	var highest: float = 840.0
	for index: int in 60:
		_simulation.step(PlayerIntent.new(0.0, index == 0, true))
		highest = minf(highest, _feet().y)
	assert_almost_eq(840.0 - highest, LevelFixtures.motion().jump_height, 2.0)
	assert_eq(_feet().y, 840.0)
	assert_true(_simulation.probe.on_floor)


func test_level_ends_are_walls() -> void:
	_start()
	_run(LEFT_ONLY, 90)
	assert_eq(_feet().x, 18.0)
	_run(1.0, 400)
	assert_eq(_feet().x, 32 * 60.0 - 18.0)


func test_blocks_stop_the_player_from_every_side() -> void:
	_level.platforms.append(LevelFixtures.platform(&"wall", Rect2i(10, 10, 2, 4)))
	_level.platforms.append(LevelFixtures.platform(&"ceiling", Rect2i(3, 11, 2, 1)))
	_start()
	_run(1.0, 120)
	assert_eq(_feet().x, 600.0 - 18.0)
	_put(900.0)
	_run(LEFT_ONLY, 120)
	assert_eq(_feet().x, 720.0 + 18.0)
	_put(240.0)
	_run(0.0, 9, true)
	assert_almost_eq(_feet().y, 720.0 + 50.0, 12.0, "the head stops at the ceiling")


func test_thorns_kill() -> void:
	_level.spikes = [Rect2i(8, 13, 2, 1)]
	_start()
	_run(1.0, 60)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_THORNS)


func test_falling_kills() -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 6, 4)), LevelFixtures.platform(&"right", Rect2i(12, 14, 20, 4))]
	_start()
	_run(1.0, 90)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_FALL)


func test_mover_carries_the_player() -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 5, 4)), LevelFixtures.platform(&"right", Rect2i(16, 14, 16, 4))]
	_level.pieces = [PieceSpec.create(PieceTypes.MOVER, Rect2i(5, 14, 3, 1), Vector2i(8, 0), 40, 0)]
	_start()
	_put(6.5 * 60.0)
	_run(0.0, 120)
	assert_almost_eq(_feet(), Vector2(14.5 * 60.0, 840.0), Vector2(1.0, 0.1), "half a period leads to the far side")
	assert_true(_simulation.probe.on_floor)


func test_lift_carries_the_player_up_and_down() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.MOVER, Rect2i(8, 13, 3, 1), Vector2i(0, -4), 40, 0)]
	_start()
	_put(9.5 * 60.0, 780.0)
	var highest: float = 780.0
	for index: int in 240:
		_simulation.step(PlayerIntent.new())
		highest = minf(highest, _feet().y)
		assert_true(_simulation.probe.on_floor)
	assert_almost_eq(highest, 540.0, 1.0)
	assert_almost_eq(_feet().y, 780.0, 1.0)


func test_crumbler_gives_way_and_returns() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.CRUMBLER, Rect2i(8, 10, 2, 1))]
	_start()
	_put(9.0 * 60.0, 600.0)
	_run(0.0, 20)
	assert_eq(_feet().y, 600.0, "it holds for a moment")
	_run(0.0, 40)
	assert_gt(_feet().y, 640.0)
	_run(0.0, 200)
	assert_true(_simulation.pieces.models[0].is_solid())


func test_mushroom_throws_the_player_higher_than_a_jump() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.BOUNCER, Rect2i(8, 13, 2, 1))]
	_start()
	_put(9.0 * 60.0, 700.0)
	_simulation.probe.on_floor = false
	var highest: float = 840.0
	for index: int in 60:
		_simulation.step(PlayerIntent.new())
		highest = minf(highest, _feet().y)
	assert_lt(highest, 840.0 - 260.0)


func test_beetle_kills_from_the_side_and_is_squashed_from_above() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.CRAWLER, Rect2i(8, 13, 6, 1), Vector2i.ZERO, 40, 50)]
	_start()
	_run(1.0, 90)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)
	_put(0.0)
	_put(_simulation.pieces.models[0].rect.get_center().x, 760.0)
	_simulation.probe.on_floor = false
	_run(0.0, 12)
	assert_false(_simulation.is_dead())
	assert_true((_simulation.pieces.models[0] as CrawlerModel).is_squashed)
	assert_lt(_simulation.probe.velocity.y, 0.0, "the player bounces off")


func test_hidden_thorns_warn_before_they_strike() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.AMBUSHER, Rect2i(8, 13, 2, 1))]
	_start()
	var thorns: AmbusherModel = _simulation.pieces.models[0]
	_run(0.0, 30)
	assert_eq(thorns.state, AmbusherModel.State.HIDDEN)
	_put(9.0 * 60.0)
	_run(0.0, 10)
	assert_eq(thorns.state, AmbusherModel.State.STIRRING)
	assert_false(_simulation.is_dead(), "there is time to react")
	_run(0.0, 30)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)


func test_pod_falls_when_someone_walks_below() -> void:
	_level.pieces = [PieceSpec.create(PieceTypes.DROPPER, Rect2i(10, 4, 1, 1), Vector2i(3, 9))]
	_start()
	_run(0.0, 60)
	var pod: DropperModel = _simulation.pieces.models[0]
	assert_eq(pod.state, DropperModel.State.HANGING)
	_put(10.5 * 60.0)
	_run(0.0, 80)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)
	_put(0.0)
	assert_eq(pod.state, DropperModel.State.HANGING, "a new attempt starts with everything in place")


func test_copied_state_continues_identically() -> void:
	for passage: Passage in PassageCatalog.create_all():
		_level = PassageProver.create_lap(passage, 60)
		_start()
		_run(1.0, 45, true)
		var copy := LevelSimulation.new(_level, LevelFixtures.motion())
		copy.copy_state(_simulation)
		for index: int in 160:
			var intent := PlayerIntent.new(1.0, index % 40 == 0, index % 40 < 20)
			_simulation.step(intent)
			copy.step(intent)
		assert_eq(copy.probe.feet, _simulation.probe.feet, passage.get_id())
		assert_eq(copy.cause, _simulation.cause, passage.get_id())

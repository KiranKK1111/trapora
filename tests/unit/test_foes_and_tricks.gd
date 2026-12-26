extends GutTest
## Creatures, tricks, gifts and food by the rules, one at a time on flat ground.

const FLOOR_Y: float = 840.0

var _level: LevelDefinition
var _simulation: LevelSimulation


func before_each() -> void:
	_level = LevelFixtures.flat()


func _start(piece: PieceSpec) -> PieceModel:
	_level.pieces = [piece]
	_simulation = LevelSimulation.new(_level, LevelFixtures.motion())
	return _simulation.pieces.models[0]


func _run(axis: float, steps: int, jump: bool = false) -> void:
	for index: int in steps:
		if _simulation.is_dead():
			return
		_simulation.step(PlayerIntent.new(axis, jump and index == 0, jump))


func _put(column: float, y: float = FLOOR_Y) -> void:
	_simulation.place(Vector2(column * Playfield.CELL, y))
	_simulation.probe.on_floor = y == FLOOR_Y


## Runs until the piece reports the event. Returns whether it did.
func _wait_for(piece: PieceModel, event: StringName, steps: int) -> bool:
	for index: int in steps:
		_simulation.step(PlayerIntent.new())
		if piece.event == event:
			return true
	return false


func _drop_on(foe: FoeModel) -> void:
	_simulation.probe.feet = Vector2(foe.rect.get_center().x, foe.rect.position.y - 12.0)
	_simulation.probe.velocity = Vector2(0.0, 200.0)
	_simulation.probe.on_floor = false
	_simulation.motor.velocity = _simulation.probe.velocity


func test_every_foe_kills_on_contact_and_is_squashed_from_above() -> void:
	for type: StringName in [PieceTypes.CRAWLER, PieceTypes.HOPPER, PieceTypes.FLYER, PieceTypes.SPITTER]:
		var foe: FoeModel = _start(PieceSpec.create(type, Rect2i(8, 12, 6, 2), Vector2i.ZERO, 30))
		_run(0.0, 5)
		_simulation.probe.feet = Vector2(foe.rect.get_center().x, foe.rect.end.y + 4.0)
		_run(0.0, 1)
		assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE, "%s kills" % type)
		_put(3.0)
		_run(0.0, 5)
		_drop_on(foe)
		_run(0.0, 20)
		assert_false(_simulation.is_dead(), "%s from above" % type)
		assert_true(foe.is_squashed, "%s is squashed" % type)


func test_foes_stay_inside_their_area() -> void:
	for type: StringName in [PieceTypes.HOPPER, PieceTypes.FLYER, PieceTypes.CRAWLER]:
		var foe: PieceModel = _start(PieceSpec.create(type, Rect2i(10, 13, 7, 1), Vector2i.ZERO, 14))
		for index: int in 600:
			_simulation.step(PlayerIntent.new())
			if foe.rect.position.x < 599.9 or foe.rect.end.x > 1020.1:
				fail_test("%s left its area" % type)
				break
	pass_test("all stayed")


func test_spitter_shoots_seeds_that_kill_and_dissolve() -> void:
	var plant: SpitterModel = _start(PieceSpec.create(PieceTypes.SPITTER, Rect2i(8, 13, 8, 1), Vector2i.ZERO, 25))
	assert_true(_wait_for(plant, &"spit", 160))
	_run(0.0, 10)
	assert_true(plant.has_seed())
	_run(0.0, 110)
	assert_false(plant.has_seed(), "it does not reach beyond the area")
	_put(10.0)
	_run(0.0, 200)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)


func test_mimic_is_harmless_until_it_wakes() -> void:
	var mimic: MimicModel = _start(PieceSpec.create(PieceTypes.MIMIC, Rect2i(8, 13, 8, 1), Vector2i.ZERO, 0, 0, &"fruit", 150))
	_run(0.0, 60)
	assert_eq(mimic.state, MimicModel.State.CALM)
	_put(10.5)
	_run(0.0, 10)
	assert_eq(mimic.state, MimicModel.State.WAKING)
	_run(0.0, 90)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE, "it catches a player who only watches")


func test_ground_falls_when_stepped_on_but_not_when_it_bluffs() -> void:
	_level.platforms = [LevelFixtures.platform(&"left", Rect2i(0, 14, 8, 4)), LevelFixtures.platform(&"right", Rect2i(12, 14, 20, 4))]
	for trigger: StringName in [PieceTrigger.STEP, PieceTrigger.NEVER]:
		_start(PieceSpec.create(PieceTypes.SHIFTER, Rect2i(8, 14, 4, 2), Vector2i(0, 12), 0, 0, trigger))
		_put(10.0)
		_run(0.0, 90)
		assert_eq(_simulation.is_dead(), trigger == PieceTrigger.STEP, trigger)


func test_ground_can_react_to_a_player_in_the_air() -> void:
	var ground: ShifterModel = _start(PieceSpec.create(PieceTypes.SHIFTER, Rect2i(8, 10, 3, 1), Vector2i(3, 0), 0, 0, PieceTrigger.AIR, 200))
	_put(6.0)
	_run(0.0, 30)
	assert_eq(ground.time, -1.0, "standing near changes nothing")
	_run(0.0, 40, true)
	assert_eq(ground.rect.position.x, 11 * Playfield.CELL, "it moved its whole way and stopped")


func test_sneaky_thorns_move_once_and_stay_deadly() -> void:
	var thorns: SneakyThornsModel = _start(PieceSpec.create(PieceTypes.SNEAKY_THORNS, Rect2i(12, 13, 2, 1), Vector2i(-3, 0), 0, 0, PieceTrigger.NEAR, 160))
	var home: float = thorns.rect.position.x
	_run(0.0, 30)
	assert_eq(thorns.rect.position.x, home)
	_put(10.0)
	_run(0.0, 40)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE, "they reach the player")
	_put(3.0)
	assert_eq(thorns.rect.position.x, home, "a new attempt starts with everything in place")


func test_crusher_slams_kills_and_climbs_back() -> void:
	var stone: CrusherModel = _start(PieceSpec.create(PieceTypes.CRUSHER, Rect2i(9, 6, 2, 2), Vector2i(0, 6), 0, 0, PieceTrigger.NEAR, 20))
	_put(10.0)
	_run(0.0, 60)
	assert_eq(_simulation.cause, LevelSimulation.CAUSE_PIECE)
	_put(8.0)
	_simulation.probe.feet.x = 9.0 * Playfield.CELL - 19.0
	assert_true(_wait_for(stone, &"slam", 60))
	assert_false(_simulation.is_dead(), "beside it one is safe")
	assert_eq(stone.rect.end.y, FLOOR_Y)
	_simulation.probe.feet.x = 3.0 * Playfield.CELL
	_run(0.0, 300)
	assert_eq(stone.state, CrusherModel.State.SLEEPING)


func test_hidden_block_appears_only_when_hit_from_below() -> void:
	var block: HiddenBlockModel = _start(PieceSpec.create(PieceTypes.HIDDEN_BLOCK, Rect2i(9, 10, 1, 1)))
	_put(9.5, 560.0)
	_run(0.0, 40)
	assert_eq(_simulation.probe.feet.y, FLOOR_Y, "one falls through it")
	assert_false(block.is_revealed)
	_run(0.0, 30, true)
	assert_true(block.is_revealed)
	_put(9.5, 560.0)
	_simulation.pieces.bump(block)
	_run(0.0, 40)
	assert_eq(_simulation.probe.feet.y, 600.0, "now it carries")


func test_gift_opens_once() -> void:
	var gift: GiftModel = _start(PieceSpec.create(PieceTypes.GIFT, Rect2i(9, 10, 1, 1), Vector2i.ZERO, 0, 0, &"berry"))
	_put(9.5)
	_run(0.0, 40, true)
	assert_true(gift.is_open)
	assert_eq(_simulation.perks.power, 1)
	_run(0.0, 40, true)
	assert_eq(_simulation.perks.power, 1, "it is empty now")


func test_nasty_gift_warns_before_it_stabs() -> void:
	var gift: GiftModel = _start(PieceSpec.create(PieceTypes.GIFT, Rect2i(9, 11, 1, 1), Vector2i.ZERO, 0, 0, GiftModel.THORNS))
	_put(9.5)
	_run(0.0, 10, true)
	assert_true(gift.is_open)
	assert_false(gift.has_thorns_out())
	_run(0.0, 15)
	assert_false(_simulation.is_dead(), "there is time to leave")
	assert_true(_wait_for(gift, &"ambush", 30))
	assert_true(gift.has_thorns_out())


func test_spring_ground_throws_the_player_up() -> void:
	_start(PieceSpec.create(PieceTypes.JACK, Rect2i(9, 14, 2, 1), Vector2i.ZERO, 0, 0, PieceTrigger.STEP))
	_put(10.0)
	var highest: float = FLOOR_Y
	for index: int in 40:
		_simulation.step(PlayerIntent.new())
		highest = minf(highest, _simulation.probe.feet.y)
	assert_lt(highest, FLOOR_Y - LevelFixtures.motion().jump_height)


func test_fake_door_laughs_and_vanishes() -> void:
	var door: FakeDoorModel = _start(PieceSpec.create(PieceTypes.FAKE_DOOR, Rect2i(12, 12, 2, 2), Vector2i.ZERO, 0, 0, &"", 160))
	_run(0.0, 20)
	assert_eq(door.time, -1.0)
	_put(11.0)
	assert_true(_wait_for(door, &"tease", 5))
	assert_true(_wait_for(door, &"vanish", 90))


func test_exit_that_runs_away_ends_exactly_at_the_real_exit() -> void:
	var level: LevelDefinition = LevelFixtures.flat(40)
	LevelGenerator.new(77, LevelFixtures.motion())._add_chase(level, false)
	assert_eq(LevelStructureValidator.new().check(level).size(), 0)
	var door: RunawayDoorModel = PieceTypes.create_model(level.pieces[-1])
	var player := PlayerProbe.new()
	for index: int in 900:
		player.feet = Vector2(door.rect.get_center().x - 60.0, FLOOR_Y)
		door.step(player, LevelSimulation.DELTA)
	assert_eq(door.jumps, door.get_jump_count())
	assert_eq(door.rect, Playfield.to_pixels(level.get_exit_cells()))


func test_every_piece_returns_to_its_start_and_copies_completely() -> void:
	for type: StringName in PieceTypes.get_all():
		var spec: PieceSpec = PieceSpec.create(type, Rect2i(8, 12, 4, 2), Vector2i(3, 2), 20, 30, PieceTrigger.NEAR, 300)
		var piece: PieceModel = PieceTypes.create_model(spec)
		var fresh: Rect2 = piece.rect
		var player := PlayerProbe.new()
		player.feet = Vector2(10.0 * Playfield.CELL, FLOOR_Y)
		for index: int in 50:
			piece.step(player, LevelSimulation.DELTA)
		var copy: PieceModel = PieceTypes.create_model(spec)
		copy.copy_state(piece)
		for index: int in 50:
			piece.step(player, LevelSimulation.DELTA)
			copy.step(player, LevelSimulation.DELTA)
		assert_eq(copy.rect, piece.rect, "%s copies its state" % type)
		assert_eq(copy.get_state_key(), piece.get_state_key(), "%s copies its state" % type)
		piece.reset()
		assert_eq(piece.rect, fresh, "%s resets" % type)

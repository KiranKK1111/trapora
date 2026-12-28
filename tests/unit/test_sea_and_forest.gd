extends GutTest
## The rules of the creatures of the sea and of trees that are not what they seem.

const DELTA: float = 1.0 / 60.0

var _swimmer: PlayerProbe
var _events: Array[StringName] = []


func before_each() -> void:
	_swimmer = PlayerProbe.new()
	_swimmer.in_water = true
	_swimmer.feet = Vector2(5000.0, 700.0)
	_events.clear()


func _create(type: StringName, cells: Rect2i, travel: Vector2i = Vector2i.ZERO, period: int = 0, reach: int = 0) -> PieceModel:
	var model: PieceModel = PieceTypes.create_model(PieceSpec.create(type, cells, travel, period, 0, &"", reach))
	model.reset()
	return model


func _run(model: PieceModel, seconds: float) -> void:
	for index: int in int(seconds / DELTA):
		model.step(_swimmer, DELTA)
		if model.event != &"":
			_events.append(model.event)
			model.event = &""


func test_jellyfish_rises_and_sinks_in_its_water() -> void:
	var jelly: JellyModel = _create(PieceTypes.JELLY, Rect2i(10, 8, 2, 6), Vector2i.ZERO, 40)
	var top: float = INF
	var bottom: float = -INF
	for index: int in 300:
		_run(jelly, DELTA * 1.5)
		top = minf(top, jelly.rect.position.y)
		bottom = maxf(bottom, jelly.rect.end.y)
	assert_between(top, 455.0, 500.0)
	assert_between(bottom, 820.0, 860.0)


func test_puffer_swells_when_somebody_comes_close_and_calms_down() -> void:
	var puffer: PufferModel = _create(PieceTypes.PUFFER, Rect2i(10, 9, 6, 3), Vector2i.ZERO, 60)
	_run(puffer, 1.0)
	assert_eq(puffer.rect.size.x, PufferModel.SMALL)
	_swimmer.feet = puffer.rect.get_center() + Vector2(120.0, 30.0)
	_run(puffer, 1.0)
	assert_eq(puffer.rect.size.x, PufferModel.LARGE)
	assert_eq(_events, [&"puffer"] as Array[StringName])
	_swimmer.feet.x += 1000.0
	_run(puffer, 2.0)
	assert_eq(puffer.rect.size.x, PufferModel.SMALL)


func test_shark_takes_aim_before_it_dashes_and_only_hunts_swimmers() -> void:
	var shark: HunterModel = _create(PieceTypes.HUNTER, Rect2i(10, 8, 30, 6), Vector2i(1, 0), 0, 300)
	_swimmer.feet = Vector2(1200.0, 700.0)
	_swimmer.in_water = false
	_run(shark, 2.0)
	assert_eq(shark.state, HunterModel.State.LURKING, "nobody is in the water")
	_swimmer.in_water = true
	_run(shark, 0.5)
	assert_eq(shark.state, HunterModel.State.AIMING)
	assert_eq(_events, [&"hunt"] as Array[StringName])
	assert_false(shark.overlaps(shark.rect), "harmless until it dashes")
	_run(shark, 0.4)
	assert_eq(shark.state, HunterModel.State.DASHING)
	assert_true(shark.overlaps(shark.rect))
	var from: float = shark.rect.position.x
	_run(shark, 1.0)
	assert_almost_eq(shark.rect.position.x - from, HunterModel.SPEED, 10.0)


func test_eel_peeks_before_it_bites() -> void:
	var eel: EelModel = _create(PieceTypes.EEL, Rect2i(20, 13, 1, 1), Vector2i(0, -5))
	_run(eel, 1.0)
	assert_eq(eel.state, EelModel.State.HIDDEN)
	_swimmer.feet = Vector2(1230.0, 700.0)
	_run(eel, 0.3)
	assert_eq(_events, [&"stir"] as Array[StringName])
	assert_false(eel.overlaps(_swimmer.get_rect()))
	_run(eel, 0.6)
	assert_true(_events.has(&"bite"))
	assert_true(eel.overlaps(_swimmer.get_rect()))
	assert_eq(eel.touch(_swimmer), PieceModel.Contact.KILL)
	_swimmer.feet.x = 5000.0
	_run(eel, 3.0)
	assert_eq(eel.state, EelModel.State.HIDDEN)


func test_clam_gives_its_pearl_once_and_then_snaps() -> void:
	var clam: ClamModel = _create(PieceTypes.CLAM, Rect2i(20, 13, 2, 1))
	assert_eq(clam.touch(_swimmer), PieceModel.Contact.COLLECT)
	assert_eq(clam.reward, ClamModel.PEARL)
	clam.event = &""
	_run(clam, ClamModel.SNAP_TIME + DELTA)
	assert_eq(_events, [&"snap"] as Array[StringName])
	assert_eq(clam.touch(_swimmer), PieceModel.Contact.KILL)
	_run(clam, ClamModel.SHUT_TIME + 0.1)
	assert_eq(clam.touch(_swimmer), PieceModel.Contact.NONE, "the pearl is gone")


func test_tree_creaks_falls_and_becomes_a_bridge() -> void:
	var tree: TimberModel = _create(PieceTypes.TIMBER, Rect2i(20, 7, 1, 7), Vector2i(1, 0), 0, 200)
	_run(tree, 1.0)
	assert_eq(tree.state, TimberModel.State.STANDING)
	_swimmer.feet = Vector2(1230.0 + 190.0, 840.0)
	_run(tree, TimberModel.CREAK_TIME * 0.5)
	assert_false(tree.overlaps(_swimmer.get_rect()), "a warning first")
	var was_hit: bool = false
	for index: int in 90:
		_run(tree, DELTA * 1.5)
		was_hit = was_hit or tree.overlaps(_swimmer.get_rect())
	assert_true(was_hit)
	assert_eq(_events, [&"creak", &"timber", &"slam"] as Array[StringName])
	assert_true(tree.is_solid())
	assert_false(tree.overlaps(_swimmer.get_rect()), "a log on the ground hurts nobody")
	assert_almost_eq(tree.rect.size.x, 420.0, 0.1)


func test_swinging_log_only_hurts_where_it_is() -> void:
	var swing: PendulumModel = _create(PieceTypes.PENDULUM, Rect2i(20, 4, 1, 1), Vector2i(0, 8), 30)
	_run(swing, 3.1)
	assert_gt(_events.count(&"swoosh"), 1)
	assert_true(swing.overlaps(Rect2(swing.rect.get_center(), Vector2(10.0, 10.0))))
	assert_false(swing.overlaps(Rect2(swing.rect.position - Vector2(80.0, 80.0), Vector2(40.0, 40.0))))


func test_a_swinging_log_kills_as_far_as_its_spikes_can_be_seen() -> void:
	var swing: PendulumModel = _create(PieceTypes.PENDULUM, Rect2i(20, 4, 1, 1), Vector2i(0, 5), 30)
	var center: Vector2 = swing.rect.get_center()
	var tips: float = PendulumView.HEIGHT * 0.45
	assert_between(PendulumModel.REACH, tips - 5.0, tips, "the reach follows the picture")
	assert_true(swing.overlaps(Rect2(center + Vector2(tips - 6.0, -5.0), Vector2(30.0, 10.0))), "a touch of the spikes kills")
	assert_false(swing.overlaps(Rect2(center + Vector2(tips + 4.0, -5.0), Vector2(30.0, 10.0))), "the air beside them does not")


func test_a_swinging_log_leaves_room_to_run_through_below() -> void:
	# As the passages hang it: seven cells above the ground, on five cells of vine.
	var ground: float = 14.0 * Playfield.CELL
	var swing: PendulumModel = _create(PieceTypes.PENDULUM, Rect2i(20, 7, 1, 1), Vector2i(0, 5), 30)
	var clear: int = 0
	var steps: int = 180
	for index: int in steps:
		swing.step(_swimmer, 1.0 / 60.0)
		if swing.rect.get_center().y + PendulumModel.REACH < ground - PlayerProbe.SIZE.y:
			clear += 1
	assert_gt(float(clear), steps * 0.6, "for most of its swing somebody can pass below it")
	assert_lt(clear, steps, "but not always")


func test_copies_behave_the_same() -> void:
	for spec: PieceSpec in [PieceSpec.create(PieceTypes.JELLY, Rect2i(10, 8, 2, 6), Vector2i.ZERO, 40), PieceSpec.create(PieceTypes.PUFFER, Rect2i(10, 9, 6, 3), Vector2i.ZERO, 60),
			PieceSpec.create(PieceTypes.HUNTER, Rect2i(8, 8, 20, 6), Vector2i(1, 0), 0, 0, &"", 60), PieceSpec.create(PieceTypes.EEL, Rect2i(12, 13, 1, 1), Vector2i(0, -5)),
			PieceSpec.create(PieceTypes.TIMBER, Rect2i(12, 7, 1, 7), Vector2i(1, 0), 0, 0, &"", 200), PieceSpec.create(PieceTypes.PENDULUM, Rect2i(12, 4, 1, 1), Vector2i(0, 8), 30)]:
		_swimmer.feet = Vector2(740.0, 700.0)
		var first: PieceModel = PieceTypes.create_model(spec)
		first.reset()
		_run(first, 1.3)
		var second: PieceModel = PieceTypes.create_model(spec)
		second.copy_state(first)
		_run(first, 0.7)
		_run(second, 0.7)
		assert_eq(second.rect, first.rect, spec.type)
		assert_eq(second.get_state_key(), first.get_state_key(), spec.type)

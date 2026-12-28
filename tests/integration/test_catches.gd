extends GutTest
## How the hero is caught. Drawing errors count as failures.

const WORLD: WorldTheme = preload("res://resources/worlds/coral_court.tres")
const GAMEPLAY: PackedScene = preload("res://scenes/gameplay/gameplay.tscn")
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")
const WORLDS: Array[String] = ["res://resources/worlds/lanternwood.tres", "res://resources/worlds/frosthollow.tres"]
const DELTA: float = 1.0 / 60.0
## Nobody wants to wait longer than this, even though a tap ends it at once.
const LONGEST: float = 2.2


func _get_killers() -> Array[PieceSpec]:
	var specs: Array[PieceSpec] = []
	for type: StringName in PieceTypes.get_all():
		if type != PieceTypes.DOOM:
			specs.append(PieceSpec.create(type, Rect2i(8, 8, 4, 6), Vector2i(1, -3), 14, 2, &"", 300))
	specs.append(PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, 18), Vector2i(60, 0), 200, 0, DoomModel.WHEEL, 10))
	return specs


func test_whatever_catches_the_hero_does_it_from_beginning_to_end() -> void:
	for spec: PieceSpec in _get_killers():
		for is_wet: bool in [false, true]:
			var model: PieceModel = PieceTypes.create_model(spec)
			var label: String = "%s %s" % [spec.type, spec.variant]
			var view: PieceView = PieceViews.create(model, WORLD)
			var layer: int = view.z_index
			add_child(view)
			var feet: Vector2 = model.rect.get_center() + Vector2(30.0, 40.0)
			var prey := Prey.new(feet, is_wet)
			var scene: CatchScene = CatchScenes.create(model)
			add_child(scene)
			scene.setup(prey, view, WORLD)
			var heard: Array[StringName] = []
			var steps: int = 0
			while not scene.is_over() and steps < 300:
				scene.advance(DELTA)
				view.sync(DELTA)
				heard.append_array(prey.events)
				prey.events.clear()
				steps += 1
				assert_true(prey.at.is_finite() and prey.stretch.is_finite() and is_finite(prey.turn), label)
				if steps % 6 == 0:
					await get_tree().process_frame
			assert_between(steps * DELTA, 0.6, LONGEST, label)
			assert_has(heard, &"lost", label)
			view.release()
			view.sync(0.0)
			assert_eq(view.z_index, layer, label)
			assert_almost_eq(view.get_transform().get_origin(), model.rect.position, Vector2.ONE * 0.1, label)
			scene.free()
			view.free()


func test_thorns_need_no_piece() -> void:
	var prey := Prey.new(Vector2(500.0, 840.0))
	var scene: CatchScene = CatchScenes.create(null)
	add_child_autofree(scene)
	scene.setup(prey, null, WORLD)
	for index: int in 80:
		scene.advance(DELTA)
	assert_true(scene.is_over())
	assert_almost_eq(prey.at.y, 840.0 - FlingScene.LYING, 0.5, "The body lies on the ground")
	assert_almost_eq(absf(prey.turn), PI * 0.5, 0.05, "It lies flat")
	assert_eq(prey.stretch, Vector2.ONE, "Nothing is pressed out of shape")


func test_the_simulation_knows_who_did_it() -> void:
	var crawler := PieceSpec.create(PieceTypes.CRAWLER, Rect2i(8, 13, 4, 1), Vector2i.ZERO, 20)
	var group := PieceGroup.new([crawler] as Array[PieceSpec])
	group.reset()
	var player := PlayerProbe.new()
	player.on_floor = true
	player.feet = group.models[0].rect.get_center() + Vector2(0.0, group.models[0].rect.size.y * 0.5)
	group.step(player, DELTA)
	assert_eq(group.contact, PieceModel.Contact.KILL)
	assert_eq(group.killer, group.models[0])
	player.feet.x += 900.0
	group.step(player, DELTA)
	assert_null(group.killer)


func test_the_hero_is_free_again_with_the_next_try() -> void:
	var session: GameplaySession = GAMEPLAY.instantiate()
	var input := ScriptedInput.new()
	add_child_autofree(session)
	session.setup(HandcraftedLevelSource.new(SEQUENCE), input, WorldLibrary.new(WORLDS))
	var player: PlayerController = session.get_node("%Player")
	session.start_level(2)
	await wait_physics_frames(3)
	# Over the gap and straight into the thorns.
	input.run_right_jumping_at(player, [750.0] as Array[float])
	var was_caught: bool = false
	var frames: int = 0
	while frames < 900:
		await get_tree().physics_frame
		frames += 1
		if session.phase == GameplaySession.Phase.DEAD and player.prey != null:
			was_caught = true
		elif was_caught:
			break
	assert_true(was_caught)
	assert_ne(session.phase, GameplaySession.Phase.DEAD)
	assert_null(player.prey)


func _knock_down(find_floor: Callable) -> Array:
	var prey := Prey.new(Vector2(500.0, 600.0), false)
	prey.find_floor = find_floor
	var scene := FlingScene.new()
	add_child_autofree(scene)
	scene.setup(prey, null, WORLD)
	var heard: Array[StringName] = []
	var steps: int = 0
	while not scene.is_over() and steps < 300:
		scene.advance(DELTA)
		heard.append_array(prey.events)
		prey.events.clear()
		steps += 1
	return [prey, heard]


func test_a_body_that_is_knocked_down_lies_on_the_ground_below_it() -> void:
	var result: Array = _knock_down(func(_x: float, _from: float) -> float: return 600.0)
	var prey: Prey = result[0]
	assert_almost_eq(prey.at.y, 600.0 - FlingScene.LYING, 1.0, "it lies on the ground")
	assert_almost_eq(absf(prey.turn), PI * 0.5, 0.1, "flat")
	assert_true((result[1] as Array).has(&"thud"), "it can be heard")


func test_a_body_that_is_hit_over_a_pit_falls_into_it() -> void:
	var result: Array = _knock_down(func(_x: float, _from: float) -> float: return INF)
	var prey: Prey = result[0]
	assert_gt(prey.at.y, 900.0, "nothing holds it up")
	assert_false((result[1] as Array).has(&"thud"), "and nothing is heard")


func test_a_body_that_is_thrown_over_an_edge_falls_past_it() -> void:
	# Ground on the right of 480 only. Without a killer the body is thrown to the left, over the edge.
	var result: Array = _knock_down(func(x: float, _from: float) -> float: return 600.0 if x >= 480.0 else INF)
	var prey: Prey = result[0]
	assert_lt(prey.at.x, 480.0)
	assert_gt(prey.at.y, 700.0, "it does not lie in the air above the pit")

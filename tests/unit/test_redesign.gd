extends GutTest
## The redesign of 2026-12-27: the light of the lantern, bodies with weight, laps with an arc, a camera that swings.

const DELTA: float = 1.0 / 60.0
const HERO: HeroDefinition = preload("res://resources/heroes/pip.tres")
const WORLD: WorldTheme = preload("res://resources/worlds/lanternwood.tres")


func _animate(animator: HeroAnimator, frames: int, speed: float, climb: float, is_on_floor: bool) -> void:
	for index: int in frames:
		animator.advance(speed, climb, is_on_floor, false, false, DELTA)


func test_heroes_have_the_proportions_of_people() -> void:
	var legs: float = HeroRig.THIGH + HeroRig.SHIN
	var height: float = -HeroPose.HEAD_Y + 16.0 * HeroRig.HEAD_SIZE
	assert_between(legs / height, 0.4, 0.5, "legs are nearly half of the height")
	assert_between(27.0 * HeroRig.HEAD_SIZE / height, 0.14, 0.22, "the head is a fifth to a seventh of it, not a third")
	assert_gt(legs, -HeroPose.HIP_Y + HeroAnimator.ANKLE, "a standing leg is not stretched")


func test_a_landing_sinks_into_the_knees_and_comes_back() -> void:
	var animator := HeroAnimator.new()
	_animate(animator, 30, 0.0, 0.0, true)
	var standing: float = animator.pose.hip.y
	_animate(animator, 30, 0.0, -800.0, false)
	_animate(animator, 5, 0.0, 0.0, true)
	assert_gt(animator.pose.hip.y, standing + 4.0, "the hips are lower just after the landing")
	assert_almost_eq(animator.pose.feet[0].y, HeroAnimator.ANKLE, 1.5, "the feet stay on the ground")
	_animate(animator, 50, 0.0, 0.0, true)
	assert_almost_eq(animator.pose.hip.y, standing, 1.2, "and the hero stands up again")


func test_braking_leans_back_and_running_leans_forward() -> void:
	var animator := HeroAnimator.new()
	_animate(animator, 50, 420.0, 0.0, true)
	assert_gt(animator.pose.shoulder.x, animator.pose.hip.x + 3.0, "running leans into the way")
	for index: int in 8:
		animator.advance(420.0 - index * 45.0, 0.0, true, false, false, DELTA)
	assert_lt(animator.pose.shoulder.x, animator.pose.hip.x + 1.0, "braking takes the lean away")


func test_a_hit_makes_the_hero_flinch_for_a_moment() -> void:
	var animator := HeroAnimator.new()
	_animate(animator, 30, 0.0, 0.0, true)
	var calm: float = animator.pose.head.x
	animator.flinch()
	_animate(animator, 6, 0.0, 0.0, true)
	assert_lt(animator.pose.head.x, calm - 2.0, "the head jerks back")
	assert_eq(animator.mood, HeroAnimator.Mood.HURT)
	_animate(animator, 40, 0.0, 0.0, true)
	assert_almost_eq(animator.pose.head.x, calm, 1.5)
	assert_eq(animator.mood, HeroAnimator.Mood.NORMAL)


func test_after_a_new_start_the_hero_gets_up_from_one_knee() -> void:
	var animator := HeroAnimator.new()
	_animate(animator, 30, 0.0, 0.0, true)
	var standing: float = animator.pose.hip.y
	animator.get_up()
	_animate(animator, 2, 0.0, 0.0, true)
	assert_gt(animator.pose.hip.y, standing + 8.0, "kneeling at first")
	_animate(animator, 40, 0.0, 0.0, true)
	assert_almost_eq(animator.pose.hip.y, standing, 1.2, "standing half a second later")


func test_a_body_without_will_hangs_limp_and_every_pose_can_be_drawn() -> void:
	var rig := HeroRig.new(HERO)
	for index: int in 60:
		rig.animator.struggle(0.0, DELTA)
		rig.update()
	assert_eq(rig.animator.mood, HeroAnimator.Mood.HURT, "the eyes are closed")
	for side: int in 2:
		assert_gt(rig.animator.pose.hands[side].y, HeroPose.SHOULDER_Y + 15.0, "the arms hang down")
	for bone: HeroRig.Bone in [HeroRig.Bone.HEAD, HeroRig.Bone.FOOT_NEAR, HeroRig.Bone.FORE_NEAR]:
		assert_true(rig.get_bone(bone).is_finite())


func test_every_piece_and_the_ground_stand_in_the_light_of_the_lantern() -> void:
	var paint: ShaderMaterial = WorldLight.get_paint()
	assert_eq(WorldLight.get_paint(), paint, "one paint for all, so it costs nothing")
	var spec := PieceSpec.create(PieceTypes.CRAWLER, Rect2i(8, 13, 4, 1), Vector2i.ZERO, 20)
	var group := PieceGroup.new([spec] as Array[PieceSpec])
	var view: PieceView = PieceViews.create(group.models[0], WORLD)
	assert_not_null(view.material, "a piece without a paint would shine through the dusk")
	view.free()
	var strip := SpikeStrip.new(Rect2i(4, 13, 3, 1), WORLD)
	assert_eq(strip.material, paint)
	strip.free()


func test_danger_is_bright_enough_to_shine_in_the_dusk() -> void:
	for color: Color in [WorldLight.EMBER, WorldLight.EMBER_CORE, WorldLight.GOLD]:
		var most: float = maxf(color.r, maxf(color.g, color.b))
		var least: float = minf(color.r, minf(color.g, color.b))
		assert_gt(most, 0.98, "the shaders keep what is brighter than 0.86")
		assert_gt((most - least) / most, 0.6, "and saturated")


func test_every_lap_has_an_arc_with_calm_and_a_peak() -> void:
	for shape: LapArc.Shape in LapArc.SHAPES:
		var lowest: float = 9.0
		var highest: float = 0.0
		for step: int in 41:
			var tension: float = LapArc.get_tension(shape, step / 40.0)
			lowest = minf(lowest, tension)
			highest = maxf(highest, tension)
		assert_lt(lowest, LapArc.TRICK_FROM, "somewhere no trick is dealt")
		assert_gt(highest, LapArc.PEAK, "somewhere it is harder than the level")
		assert_between(highest, 1.0, 1.2, "but never much harder")
		assert_lt(LapArc.get_tension(shape, 1.0), LapArc.CALM, "every lap lets go before its lantern")


func test_arcs_take_turns_and_the_last_lap_climbs() -> void:
	for number: int in range(1, 40):
		var last: int = 4
		assert_eq(LapArc.choose(number, last, last), LapArc.Shape.RISING)
		for lap: int in range(1, last + 1):
			assert_ne(LapArc.choose(number, lap, last), LapArc.choose(number, lap - 1, last) if lap > 1 or number > 1 else -1, "level %d lap %d" % [number, lap])
	assert_eq(LapArc.choose(1, 0, 4), LapArc.Shape.RISING, "the very first lap begins gently")


func test_the_camera_gathers_speed_and_does_not_overshoot() -> void:
	var camera := PlayfieldCamera.new()
	add_child_autofree(camera)
	camera.set_level_width(20000.0)
	camera.snap_to(Vector2(5000.0, 780.0))
	var start: float = camera.position.x
	var first_step: float = 0.0
	var farthest: float = start
	for index: int in 240:
		camera.follow(Vector2(5600.0, 780.0), 0.0, DELTA)
		if index == 0:
			first_step = camera.position.x - start
		farthest = maxf(farthest, camera.position.x)
	assert_lt(first_step, 600.0 * 0.02, "it does not jump to full speed")
	assert_gt(first_step, 0.0)
	assert_almost_eq(camera.position.x, 5600.0 + PlayfieldCamera.RESTING_AHEAD, 3.0, "it arrives")
	assert_lt(farthest, 5600.0 + PlayfieldCamera.RESTING_AHEAD + 2.0, "and does not swing past")


func test_a_hard_landing_makes_the_picture_dip_and_come_back() -> void:
	var camera := PlayfieldCamera.new()
	add_child_autofree(camera)
	camera.dip(8.0)
	await wait_physics_frames(2)
	assert_gt(camera.offset.y, 3.0)
	await wait_physics_frames(40)
	assert_eq(camera.offset, Vector2.ZERO)
	camera.shake_enabled = false
	camera.dip(8.0)
	await wait_physics_frames(2)
	assert_eq(camera.offset, Vector2.ZERO, "not for players who are sensitive to motion")


func _create_hunter(variant: StringName) -> DoomModel:
	var spec := PieceSpec.create(PieceTypes.DOOM, Rect2i(0, 0, 1, Playfield.ROWS), Vector2i(60, 0), 200, 0, variant, 10)
	var group := PieceGroup.new([spec] as Array[PieceSpec])
	assert_eq(group.hunter, group.models[0], "the level knows who hunts")
	return group.models[0]


func test_the_great_wheel_is_a_few_times_as_tall_as_the_hero() -> void:
	# As tall as the hero is drawn, from the soles to the top of the head.
	var hero: float = -HeroPose.HEAD_Y + 16.0 * HeroRig.HEAD_SIZE
	var height: float = DoomView.WHEEL_RADIUS * 2.0
	assert_between(height / hero, 2.5, 5.5, "large, but it can be seen whole")
	assert_lt(height, Playfield.SCREEN.y * 0.4)
	assert_true(Sculpture.SHEETS.has(&"engine_wheel"))
	for gone: StringName in [&"ogre", &"python", &"great_shark"]:
		assert_false(Sculpture.SHEETS.has(gone), "no creature hunts from behind any more")


func test_the_wheel_stands_on_the_ground_it_crosses() -> void:
	var doom: DoomModel = _create_hunter(DoomModel.WHEEL)
	doom.reset()
	doom.is_awake = true
	var view := DoomView.new(doom, WORLD)
	add_child_autofree(view)
	# Flat ground, then a step two rows up, then a pit.
	view.floors = PackedFloat32Array()
	for column: int in 60:
		view.floors.append(840.0 if column < 20 else INF if column >= 40 else 720.0)
	doom.edge = 600.0
	doom._place()
	view.sync(0.016)
	assert_almost_eq(view.get_wheel_center().y, 840.0 - DoomView.WHEEL_RADIUS, 4.0, "on the low ground")
	doom.edge = 1800.0
	doom._place()
	for index: int in 60:
		view.sync(0.016)
	assert_almost_eq(view.get_wheel_center().y, 720.0 - DoomView.WHEEL_RADIUS, 4.0, "up the step")
	doom.edge = 2900.0
	doom._place()
	for index: int in 60:
		view.sync(0.016)
	var sunk: float = 720.0 + DoomView.WHEEL_RADIUS * DoomView.SINK
	assert_almost_eq(view.get_wheel_center().y, sunk - DoomView.WHEEL_RADIUS, 4.0, "into a pit wider than itself it sinks, but not out of sight")


func test_a_wheel_rolls_over_gaps_and_steps_as_a_wheel_does() -> void:
	var radius: float = DoomView.WHEEL_RADIUS
	# Flat ground with a gap of three columns, and later a step up of two rows.
	var heights := PackedFloat32Array()
	for column: int in 60:
		heights.append(INF if column >= 20 and column < 23 else 840.0 if column < 40 else 720.0)
	assert_almost_eq(DoomView.get_rest(heights, 600.0, radius), 840.0, 0.01, "flat ground carries it")
	# In the middle of the gap it rests on both edges, 90 pixels to either side: it dips by 150 - 120.
	assert_almost_eq(DoomView.get_rest(heights, 1290.0, radius), 870.0, 0.01, "a gap narrower than the wheel makes it dip")
	var before: float = 840.0
	var x: float = 2100.0
	while x < 2500.0:
		var rest: float = DoomView.get_rest(heights, x, radius)
		assert_lte(rest, before + 0.01, "towards a step it only rises")
		assert_lt(before - rest, 24.0, "and it rolls up over the corner, it does not jump")
		before = rest
		x += 4.0
	assert_almost_eq(before, 720.0, 0.01, "then it is on top")
	assert_eq(DoomView.get_rest(PackedFloat32Array([INF, INF, INF, INF, INF, INF, INF, INF]), 240.0, radius), INF, "nothing below")


func test_the_camera_shows_hunter_and_hunted_together() -> void:
	var ahead: Array[float] = []
	for is_chased: bool in [false, true]:
		var camera := PlayfieldCamera.new()
		add_child_autofree(camera)
		camera.set_level_width(40000.0)
		camera.snap_to(Vector2(5000.0, 780.0))
		camera.is_chased = is_chased
		var x: float = 5000.0
		for index: int in 300:
			x += 420.0 * DELTA
			camera.follow(Vector2(x, 780.0), 420.0, DELTA)
		ahead.append(camera.position.x - x)
	assert_gt(ahead[0], 200.0, "normally it looks far ahead")
	assert_lt(ahead[1], ahead[0] * 0.5, "in a chase it looks back as well")
	assert_gt(ahead[1], 0.0)

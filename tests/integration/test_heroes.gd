extends GutTest
## Every hero that can be chosen has to look right in every kind of movement.

const MAIN: PackedScene = preload("res://scenes/bootstrap/main.tscn")
const DELTA: float = 1.0 / 60.0
const WALK: float = 150.0
const RUN: float = 420.0
## Nothing of a hero may be further from the feet than this.
const REACH: float = 130.0

class Canvas:
	extends Node2D
	var rig: HeroRig

	func _draw() -> void:
		rig.draw_on(self)

var _heroes: Array[HeroDefinition]


func before_all() -> void:
	var main: Main = MAIN.instantiate()
	_heroes = main.heroes
	main.free()


func test_heroes_can_be_told_apart() -> void:
	assert_eq(_heroes.size(), 24)
	var names: Dictionary[String, bool] = {}
	for hero: HeroDefinition in _heroes:
		assert_ne(hero.title, "")
		names[String(hero.id) + "/" + hero.title] = true
	assert_eq(names.size(), _heroes.size())


func test_every_hero_can_be_drawn_in_every_movement() -> void:
	# Speed, upward speed, on the floor, rushing, cheering.
	var movements: Array[Array] = [[0.0, 0.0, true, false, false], [WALK, 0.0, true, false, false], [RUN, 0.0, true, false, false],
		[RUN, 700.0, false, false, false], [RUN, -600.0, false, false, false], [RUN * 1.5, 0.0, true, true, false], [0.0, 0.0, true, false, true]]
	for hero: HeroDefinition in _heroes:
		var rig := HeroRig.new(hero)
		var canvas := Canvas.new()
		canvas.rig = rig
		add_child_autofree(canvas)
		assert_gt(rig.get_point_count(), 100, hero.title)
		for movement: Array in movements:
			for index: int in 40:
				rig.animator.advance.callv(movement + [DELTA])
				rig.update()
				for bone: HeroRig.Bone in [HeroRig.Bone.HEAD, HeroRig.Bone.FOOT_FAR, HeroRig.Bone.FOOT_NEAR, HeroRig.Bone.FORE_NEAR]:
					var place: Transform2D = rig.get_bone(bone)
					if not place.is_finite() or place.origin.length() > REACH:
						fail_test("%s loses a limb: %s" % [hero.title, movement])
						return
			canvas.queue_redraw()
			await wait_process_frames(1)


func test_feet_do_not_slide_over_the_ground() -> void:
	for speed: float in [60.0, WALK, 250.0, RUN] as Array[float]:
		var animator := HeroAnimator.new()
		for index: int in 60:
			animator.advance(speed, 0.0, true, false, false, DELTA)
		var pushed: float = 0.0
		var frames: int = 0
		for index: int in 240:
			var before: Array[Vector2] = animator.pose.feet.duplicate()
			animator.advance(speed, 0.0, true, false, false, DELTA)
			for side: int in 2:
				var after: Vector2 = animator.pose.feet[side]
				if is_equal_approx(before[side].y, -4.0) and is_equal_approx(after.y, -4.0) and after.x < before[side].x:
					pushed += before[side].x - after.x
					frames += 1
		assert_gt(frames, 20)
		assert_almost_eq(pushed / frames / DELTA * HeroAnimator.SIZE, speed, speed * 0.1, "a foot on the ground moves back as fast as the hero moves ahead")

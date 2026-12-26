extends GutTest

const SCREEN := Rect2(0, 0, 1920, 1080)

var _pad: VirtualPad
var _configuration: ControlConfiguration
var _tracker: TouchTracker


func before_each() -> void:
	_pad = VirtualPad.new()
	_configuration = ControlConfiguration.new()
	_rebuild()


func _rebuild() -> void:
	_tracker = TouchTracker.new(_pad, TouchLayout.new(SCREEN, _configuration))


func test_buttons_steer() -> void:
	_tracker.press(0, _tracker.layout.left_button)
	assert_eq(_pad.poll().axis, -1.0)
	_tracker.release(0)
	assert_eq(_pad.poll().axis, 0.0)


func test_sliding_between_buttons_reverses_without_lifting() -> void:
	_tracker.press(0, _tracker.layout.left_button)
	_tracker.move(0, _tracker.layout.right_button)
	assert_eq(_pad.poll().axis, 1.0)


func test_steer_and_jump_together() -> void:
	_tracker.press(0, _tracker.layout.right_button)
	_tracker.press(1, _tracker.layout.jump_button)
	var intent: PlayerIntent = _pad.poll()
	assert_eq(intent.axis, 1.0)
	assert_true(intent.jump_pressed)
	_tracker.release(1)
	intent = _pad.poll()
	assert_eq(intent.axis, 1.0, "releasing jump must not stop steering")
	assert_false(intent.jump_held)


func test_press_is_reported_once_and_hold_continues() -> void:
	_tracker.press(0, _tracker.layout.jump_button)
	assert_true(_pad.poll().jump_pressed)
	var second: PlayerIntent = _pad.poll()
	assert_false(second.jump_pressed)
	assert_true(second.jump_held)


func test_tap_shorter_than_a_step_is_not_lost() -> void:
	_tracker.press(0, _tracker.layout.jump_button)
	_tracker.release(0)
	assert_true(_pad.poll().jump_pressed)


func test_second_steering_finger_is_ignored() -> void:
	_tracker.press(0, _tracker.layout.left_button)
	_tracker.press(1, _tracker.layout.right_button)
	assert_eq(_pad.poll().axis, -1.0)
	_tracker.release(1)
	assert_eq(_pad.poll().axis, -1.0)


func test_release_all_clears_everything() -> void:
	_tracker.press(0, _tracker.layout.left_button)
	_tracker.press(1, _tracker.layout.jump_button)
	_tracker.release_all()
	var intent: PlayerIntent = _pad.poll()
	assert_eq(intent.axis, 0.0)
	assert_false(intent.jump_pressed or intent.jump_held)


func test_left_handed_swaps_sides() -> void:
	_configuration.left_handed = true
	_rebuild()
	assert_gt(_tracker.layout.steer_center.x, SCREEN.get_center().x)
	_tracker.press(0, _tracker.layout.jump_button)
	assert_true(_pad.poll().jump_pressed)


func test_floating_stick_is_analog_and_reverses_after_overshoot() -> void:
	_configuration.scheme = ControlConfiguration.Scheme.FLOATING_STICK
	_rebuild()
	var start := Vector2(300, 700)
	var radius: float = _tracker.layout.radius
	_tracker.press(0, start)
	assert_eq(_pad.poll().axis, 0.0)
	_tracker.move(0, start + Vector2(radius * 0.5, 0))
	assert_almost_eq(_pad.poll().axis, 0.5, 0.001)
	_tracker.move(0, start + Vector2(radius * 3.0, 0))
	assert_almost_eq(_pad.poll().axis, 1.0, 0.001)
	_tracker.move(0, start + Vector2(radius * 1.5, 0))
	assert_lt(_pad.poll().axis, 0.0)


func test_default_buttons_stay_in_the_control_band() -> void:
	var band_top: float = (Playfield.ROWS - Playfield.CONTROL_BAND_ROWS) * Playfield.CELL
	var layout: TouchLayout = _tracker.layout
	for center: Vector2 in [layout.left_button, layout.right_button, layout.jump_button]:
		assert_gte(center.y - layout.radius, band_top)
		assert_true(SCREEN.encloses(Rect2(center, Vector2.ZERO).grow(layout.radius)))


func test_buttons_respect_the_safe_area() -> void:
	var safe := Rect2(110, 0, 2180, 1050)
	var layout := TouchLayout.new(safe, _configuration)
	for center: Vector2 in [layout.left_button, layout.right_button, layout.jump_button]:
		assert_true(safe.encloses(Rect2(center, Vector2.ZERO).grow(layout.radius)))


func test_safe_area_scales_from_window_to_viewport() -> void:
	var area: Rect2 = SafeArea.convert_area(Rect2(120, 0, 2280, 1080), Vector2(2400, 1080), Rect2(0, 0, 2400, 1080))
	assert_eq(area, Rect2(120, 0, 2280, 1080))
	area = SafeArea.convert_area(Rect2(100, 0, 1100, 540), Vector2(1200, 540), Rect2(0, 0, 2400, 1080))
	assert_eq(area, Rect2(200, 0, 2200, 1080))
	assert_eq(SafeArea.convert_area(Rect2(), Vector2(1200, 540), SCREEN), SCREEN, "no data means whole screen")

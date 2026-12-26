extends GutTest

const DELTA: float = 1.0 / 60.0

var _config: PlayerMotionConfig
var _motor: PlayerMotor


func before_each() -> void:
	_config = PlayerMotionConfig.new()
	_motor = PlayerMotor.new(_config)


## Jumps from flat ground and returns the highest point reached.
func _jump_apex(hold_steps: int, delta: float = DELTA) -> float:
	var height: float = 0.0
	var apex: float = 0.0
	for index: int in 600:
		var intent := PlayerIntent.new(0.0, index == 0, index < hold_steps)
		height -= _motor.step(intent, index == 0, delta).y * delta
		apex = maxf(apex, height)
		if height <= 0.0:
			break
	return apex


func test_full_jump_reaches_configured_height() -> void:
	assert_almost_eq(_jump_apex(600), _config.jump_height, 2.0)


func test_jump_height_does_not_depend_on_step_rate() -> void:
	for rate: float in [30.0, 60.0, 120.0]:
		_motor.reset()
		assert_almost_eq(_jump_apex(1000, 1.0 / rate), _config.jump_height, 2.0, "%d steps per second" % rate)


func test_short_press_jumps_lower() -> void:
	var full: float = _jump_apex(600)
	_motor.reset()
	var tap: float = _jump_apex(1)
	assert_between(tap, full * 0.1, full * 0.6)


func test_coyote_jump_works_inside_window_only() -> void:
	for step_count: int in [2, 12]:
		_motor.reset()
		_motor.step(PlayerIntent.new(), true, DELTA)
		for index: int in step_count:
			_motor.step(PlayerIntent.new(), false, DELTA)
		_motor.step(PlayerIntent.new(0.0, true), false, DELTA)
		assert_eq(_motor.jumped, step_count * DELTA < _config.coyote_time, "%d steps after leaving" % step_count)


func test_buffered_jump_works_inside_window_only() -> void:
	for step_count: int in [3, 12]:
		_motor.reset()
		_motor.step(PlayerIntent.new(0.0, true), false, DELTA)
		for index: int in step_count:
			_motor.step(PlayerIntent.new(), false, DELTA)
		_motor.step(PlayerIntent.new(), true, DELTA)
		assert_eq(_motor.jumped, step_count * DELTA < _config.jump_buffer_time, "%d steps before landing" % step_count)


func test_cannot_jump_again_in_the_air() -> void:
	_motor.step(PlayerIntent.new(0.0, true), true, DELTA)
	assert_true(_motor.jumped)
	_motor.step(PlayerIntent.new(0.0, true), false, DELTA)
	assert_false(_motor.jumped)


func test_reaches_run_speed_quickly_and_never_exceeds_it() -> void:
	for index: int in 9:
		_motor.step(PlayerIntent.new(1.0), true, DELTA)
	assert_almost_eq(_motor.velocity.x, _config.run_speed, 0.01)


func test_stops_quickly() -> void:
	_motor.velocity.x = _config.run_speed
	for index: int in 6:
		_motor.step(PlayerIntent.new(), true, DELTA)
	assert_eq(_motor.velocity.x, 0.0)


func test_partial_axis_walks() -> void:
	for index: int in 30:
		_motor.step(PlayerIntent.new(0.4), true, DELTA)
	assert_almost_eq(_motor.velocity.x, _config.run_speed * 0.4, 0.01)


func test_fall_speed_is_limited() -> void:
	for index: int in 300:
		_motor.step(PlayerIntent.new(), false, DELTA)
	assert_eq(_motor.velocity.y, _config.max_fall_speed)

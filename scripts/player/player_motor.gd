class_name PlayerMotor
extends RefCounted
## The rules of player movement, without any scene or physics dependency.
##
## The game and the level validator both use this class, so a level is validated against real movement.

var velocity: Vector2 = Vector2.ZERO
## True only for the step in which a jump started.
var jumped: bool = false
## Allows one more jump in the air.
var can_air_jump: bool = false

var _config: PlayerMotionConfig
var _coyote_left: float = 0.0
var _buffer_left: float = 0.0
var _can_cut_jump: bool = false
var _has_air_jump: bool = false


func _init(config: PlayerMotionConfig) -> void:
	_config = config


func reset() -> void:
	velocity = Vector2.ZERO
	jumped = false
	_coyote_left = 0.0
	_buffer_left = 0.0
	_can_cut_jump = false


## Throws the player upward. Releasing jump does not shorten this.
func launch(speed: float) -> void:
	velocity.y = -speed
	_coyote_left = 0.0
	_buffer_left = 0.0
	_can_cut_jump = false


func copy_state(from: PlayerMotor) -> void:
	velocity = from.velocity
	jumped = from.jumped
	_coyote_left = from._coyote_left
	_buffer_left = from._buffer_left
	_can_cut_jump = from._can_cut_jump
	_has_air_jump = from._has_air_jump


## Advances one step and returns the velocity to move with.
## The caller writes the velocity left after collisions back to [member velocity].
func step(intent: PlayerIntent, on_floor: bool, delta: float) -> Vector2:
	_update_horizontal(intent.axis, on_floor, delta)
	_update_timers(intent, on_floor, delta)
	jumped = _buffer_left > 0.0 and _coyote_left > 0.0
	if on_floor:
		_has_air_jump = true
	elif not jumped and can_air_jump and _has_air_jump and intent.jump_pressed:
		_has_air_jump = false
		jumped = true
	if jumped:
		velocity.y = -_config.get_jump_speed(delta)
		_buffer_left = 0.0
		_coyote_left = 0.0
		_can_cut_jump = true
	else:
		_update_vertical(intent, on_floor, delta)
	return velocity


func _update_horizontal(axis: float, on_floor: bool, delta: float) -> void:
	var target: float = axis * _config.run_speed
	var speeding_up: bool = absf(target) > absf(velocity.x) and target * velocity.x >= 0.0
	var rate: float
	if on_floor:
		rate = _config.ground_acceleration if speeding_up else _config.ground_deceleration
	elif is_zero_approx(axis):
		rate = _config.air_deceleration
	else:
		rate = _config.air_acceleration
	velocity.x = move_toward(velocity.x, target, rate * delta)


func _update_timers(intent: PlayerIntent, on_floor: bool, delta: float) -> void:
	_coyote_left = _config.coyote_time if on_floor else maxf(_coyote_left - delta, 0.0)
	_buffer_left = _config.jump_buffer_time if intent.jump_pressed else maxf(_buffer_left - delta, 0.0)


func _update_vertical(intent: PlayerIntent, on_floor: bool, delta: float) -> void:
	if on_floor:
		velocity.y = 0.0
		_can_cut_jump = false
		return
	if velocity.y >= 0.0:
		_can_cut_jump = false
	elif _can_cut_jump and not intent.jump_held:
		velocity.y *= _config.jump_cut
		_can_cut_jump = false
	var gravity: float = _config.get_rise_gravity()
	if velocity.y >= 0.0:
		gravity *= _config.fall_gravity_scale
	velocity.y = minf(velocity.y + gravity * delta, _config.max_fall_speed)

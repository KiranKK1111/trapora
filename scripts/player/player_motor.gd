class_name PlayerMotor
extends RefCounted
## The rules of player movement, without any scene or physics dependency.
##
## The game and the level validator both use this class, so a level is validated against real movement.

## How long a kick cannot be steered against.
const KICK_TIME: float = 0.35
## How deep the feet are when swimming begins, when the head is just above the water, and when a leap is still possible.
const SWIM_DEPTH: float = 20.0
const FLOAT_DEPTH: float = 36.0
const LEAP_DEPTH: float = 70.0
## A press that came a little too deep still becomes a leap when the swimmer gets there within this time.
const LEAP_BUFFER: float = 0.45
## Pull towards the surface for a player who floats there.
const FLOAT_RATE: float = 7.0
## Share of the force of a current that becomes speed.
const DRIFT: float = 0.16

var velocity: Vector2 = Vector2.ZERO
## True only for the step in which a jump started.
var jumped: bool = false
## Allows one more jump in the air.
var can_air_jump: bool = false
## Above 1 during the star rush.
var speed_scale: float = 1.0
## How deep the feet are below the surface of water, or negative on land. Set it before each step.
var depth: float = -1.0
## The force of currents. It only matters in water.
var drift: Vector2 = Vector2.ZERO
## True only for the step in which a swimmer made a stroke.
var stroked: bool = false

var _config: PlayerMotionConfig
var _coyote_left: float = 0.0
var _buffer_left: float = 0.0
var _can_cut_jump: bool = false
var _has_air_jump: bool = false
var _kick_left: float = 0.0
var _leap_left: float = 0.0


func _init(config: PlayerMotionConfig) -> void:
	_config = config


func reset() -> void:
	velocity = Vector2.ZERO
	speed_scale = 1.0
	jumped = false
	stroked = false
	depth = -1.0
	drift = Vector2.ZERO
	_coyote_left = 0.0
	_buffer_left = 0.0
	_can_cut_jump = false
	_kick_left = 0.0
	_leap_left = 0.0


## Throws the player upward, and sideways with [param kick]. Releasing jump does not shorten this.
func launch(speed: float, kick: float = 0.0) -> void:
	velocity.y = -speed
	if kick != 0.0:
		velocity.x = kick
		_kick_left = KICK_TIME
	_coyote_left = 0.0
	_buffer_left = 0.0
	_can_cut_jump = false


func is_swimming() -> bool:
	return depth >= SWIM_DEPTH


func copy_state(from: PlayerMotor) -> void:
	velocity = from.velocity
	jumped = from.jumped
	depth = from.depth
	_coyote_left = from._coyote_left
	_buffer_left = from._buffer_left
	_can_cut_jump = from._can_cut_jump
	_has_air_jump = from._has_air_jump
	_kick_left = from._kick_left
	_leap_left = from._leap_left


## Advances one step and returns the velocity to move with.
## The caller writes the velocity left after collisions back to [member velocity].
func step(intent: PlayerIntent, on_floor: bool, delta: float) -> Vector2:
	stroked = false
	if is_swimming():
		_swim(intent, on_floor, delta)
		return velocity
	_leap_left = 0.0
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
	if _kick_left > 0.0:
		_kick_left -= delta
		return
	var target: float = axis * _config.run_speed * speed_scale
	var speeding_up: bool = absf(target) > absf(velocity.x) and target * velocity.x >= 0.0
	var rate: float
	if on_floor:
		rate = _config.ground_acceleration if speeding_up else _config.ground_deceleration
	elif is_zero_approx(axis):
		rate = _config.air_deceleration
	else:
		rate = _config.air_acceleration
	velocity.x = move_toward(velocity.x, target, rate * speed_scale * delta)


## Holding jump swims up and stays at the surface, letting go sinks slowly. A press is a strong stroke, and near the
## surface a leap out of the water.
func _swim(intent: PlayerIntent, on_floor: bool, delta: float) -> void:
	_coyote_left = 0.0
	_buffer_left = 0.0
	_can_cut_jump = false
	_has_air_jump = true
	_leap_left = LEAP_BUFFER if intent.jump_pressed else maxf(_leap_left - delta, 0.0)
	jumped = _leap_left > 0.0 and depth <= LEAP_DEPTH
	stroked = intent.jump_pressed and not jumped
	if _kick_left > 0.0:
		_kick_left -= delta
	else:
		var pace: float = _config.run_speed * _config.wading if on_floor else _config.swim_speed
		var goal: float = intent.axis * pace + drift.x * DRIFT
		var is_pushing: bool = not is_zero_approx(intent.axis) or drift.x != 0.0
		velocity.x = move_toward(velocity.x, goal, (_config.swim_acceleration if is_pushing else _config.water_drag) * delta)
	if jumped:
		velocity.y = -_config.get_jump_speed(delta) * _config.leap
		_leap_left = 0.0
	elif stroked:
		velocity.y = minf(velocity.y, -_config.stroke_speed)
	elif on_floor and not intent.jump_held and drift.y >= 0.0:
		velocity.y = 0.0
	else:
		var climb: float = _config.sink_speed
		if intent.jump_held:
			climb = clampf((FLOAT_DEPTH - depth) * FLOAT_RATE, -_config.rise_speed, _config.sink_speed)
		velocity.y = move_toward(velocity.y, climb + drift.y * DRIFT, _config.buoyancy * delta)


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

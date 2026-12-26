class_name TouchTracker
extends RefCounted
## Assigns fingers to controls and turns their movement into virtual pad state.

const NO_FINGER: int = -1
## Fraction of the button radius around the centre that keeps the previous direction.
const BUTTON_DEAD_ZONE: float = 0.1
const STICK_DEAD_ZONE: float = 0.15

var layout: TouchLayout

var _pad: VirtualPad
var _steer_finger: int = NO_FINGER
var _jump_finger: int = NO_FINGER
var _stick_origin: Vector2


func _init(pad: VirtualPad, p_layout: TouchLayout) -> void:
	_pad = pad
	layout = p_layout


func press(finger: int, point: Vector2) -> void:
	if layout.is_steering_side(point):
		if _steer_finger == NO_FINGER:
			_steer_finger = finger
			_stick_origin = point
			_steer(point)
	else:
		# The newest finger owns jump, so alternating two fingers works.
		_jump_finger = finger
		_pad.press_jump()


func move(finger: int, point: Vector2) -> void:
	if finger == _steer_finger:
		_steer(point)


func release(finger: int) -> void:
	if finger == _steer_finger:
		_steer_finger = NO_FINGER
		_pad.axis = 0.0
	elif finger == _jump_finger:
		_jump_finger = NO_FINGER
		_pad.release_jump()


func release_all() -> void:
	_steer_finger = NO_FINGER
	_jump_finger = NO_FINGER
	_pad.clear()


func is_steering() -> bool:
	return _steer_finger != NO_FINGER


func is_jumping() -> bool:
	return _jump_finger != NO_FINGER


func get_axis() -> float:
	return _pad.axis


func get_stick_origin() -> Vector2:
	return _stick_origin


func _steer(point: Vector2) -> void:
	if layout.scheme == ControlConfiguration.Scheme.FLOATING_STICK:
		_steer_stick(point)
	else:
		_steer_buttons(point)


func _steer_buttons(point: Vector2) -> void:
	var distance: float = point.x - layout.steer_center.x
	if absf(distance) > layout.radius * BUTTON_DEAD_ZONE:
		_pad.axis = signf(distance)


func _steer_stick(point: Vector2) -> void:
	# The origin follows a thumb that drags too far, so reversing is always quick.
	_stick_origin.x = clampf(_stick_origin.x, point.x - layout.radius, point.x + layout.radius)
	var tilt: float = (point.x - _stick_origin.x) / layout.radius
	_pad.axis = tilt if absf(tilt) > STICK_DEAD_ZONE else 0.0

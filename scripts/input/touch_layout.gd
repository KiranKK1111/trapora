class_name TouchLayout
extends RefCounted
## Where the touch controls sit for one screen size and configuration.

const BUTTON_RADIUS: float = 95.0
const EDGE_GAP: float = 24.0
const BUTTON_SPACING: float = 26.0

var scheme: ControlConfiguration.Scheme
var radius: float
## Midpoint between the left and right buttons.
var steer_center: Vector2
var left_button: Vector2
var right_button: Vector2
var jump_button: Vector2

var _split_x: float
var _steer_on_left: bool


func _init(screen: Rect2, configuration: ControlConfiguration) -> void:
	scheme = configuration.scheme
	radius = BUTTON_RADIUS * configuration.size_scale
	_split_x = screen.get_center().x
	_steer_on_left = not configuration.left_handed

	var reach: float = radius + BUTTON_SPACING * 0.5
	var steer_inset := Vector2(EDGE_GAP + radius + reach, EDGE_GAP + radius) + configuration.steer_offset
	var jump_inset := Vector2(EDGE_GAP + radius, EDGE_GAP + radius) + configuration.jump_offset
	steer_center = _from_corner(screen, steer_inset, _steer_on_left)
	jump_button = _from_corner(screen, jump_inset, not _steer_on_left)
	left_button = steer_center - Vector2(reach, 0.0)
	right_button = steer_center + Vector2(reach, 0.0)


## The screen is split in half, so a thumb never has to hit a button exactly.
func is_steering_side(point: Vector2) -> bool:
	return (point.x < _split_x) == _steer_on_left


func _from_corner(screen: Rect2, inset: Vector2, on_left: bool) -> Vector2:
	var x: float = screen.position.x + inset.x if on_left else screen.end.x - inset.x
	return Vector2(x, screen.end.y - inset.y)

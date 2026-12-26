class_name PlayfieldCamera
extends Camera2D
## Follows the player sideways and looks ahead in the running direction. The height never changes, because every
## level is exactly one screen tall.

const SHAKE_FADE: float = 60.0
const FOLLOW_RATE: float = 6.0
## Seconds of running shown in advance.
const LOOK_AHEAD: float = 0.62
## The player starts a lap left of the middle, so what comes next is visible.
const RESTING_AHEAD: float = 130.0
const AHEAD_RATE: float = 2.2
const CLOSE_ZOOM: float = 1.35
const CLOSE_Y: float = 640.0

## Turned off for players who are sensitive to motion.
var shake_enabled: bool = true

var _shake: float = 0.0
var _ahead: float = RESTING_AHEAD
var _level_width: float = Playfield.SCREEN.x


func _init() -> void:
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position = Playfield.SCREEN * 0.5


func _ready() -> void:
	make_current()


## The title is shown from closer up.
func show_close_up(is_close: bool) -> void:
	zoom = Vector2.ONE * (CLOSE_ZOOM if is_close else 1.0)
	position.y = CLOSE_Y if is_close else Playfield.SCREEN.y * 0.5


func set_level_width(width: float) -> void:
	_level_width = width


## Moves there at once.
func snap_to(target: Vector2) -> void:
	_ahead = RESTING_AHEAD
	position.x = _keep_inside(target.x + _ahead)
	reset_physics_interpolation()


func follow(target: Vector2, speed: float, delta: float) -> void:
	if absf(speed) > 60.0:
		_ahead = lerpf(_ahead, speed * LOOK_AHEAD, 1.0 - exp(-delta * AHEAD_RATE))
	position.x = _keep_inside(lerpf(position.x, target.x + _ahead, 1.0 - exp(-delta * FOLLOW_RATE)))


## [param strength] is the largest displacement in pixels.
func shake(strength: float) -> void:
	if shake_enabled:
		_shake = maxf(_shake, strength)


func _physics_process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(_shake - SHAKE_FADE * delta, 0.0)
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake


## Shows nothing beyond the ends of the level. A level narrower than the screen is centred.
func _keep_inside(x: float) -> float:
	var half: float = get_viewport_rect().size.x * 0.5 / zoom.x
	if _level_width <= half * 2.0:
		return _level_width * 0.5
	return clampf(x, half, _level_width - half)

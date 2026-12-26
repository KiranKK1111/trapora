class_name PlayfieldCamera
extends Camera2D
## Follows the player and looks ahead in the running direction. It never shows anything above or below the level.

const SHAKE_FADE: float = 60.0
const FOLLOW_RATE: float = 6.0
## Seconds of running shown in advance.
const LOOK_AHEAD: float = 0.62
## The player starts a lap left of the middle, so what comes next is visible.
const RESTING_AHEAD: float = 130.0
const AHEAD_RATE: float = 2.2
const PLAY_ZOOM: float = 1.2
const CLOSE_ZOOM: float = 1.7
const CLOSE_Y: float = 640.0
## The view rises only for a player who is this far above the lowest ground, and does so gently.
const CLIMB_FREE: float = 200.0
const CLIMB_RATE: float = 3.0

## Turned off for players who are sensitive to motion.
var shake_enabled: bool = true

var _shake: float = 0.0
var _ahead: float = RESTING_AHEAD
var _level_width: float = Playfield.SCREEN.x
var _is_close: bool = false


func _init() -> void:
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position = Playfield.SCREEN * 0.5


func _ready() -> void:
	make_current()


## The title is shown from closer up.
func show_close_up(is_close: bool) -> void:
	_is_close = is_close
	zoom = Vector2.ONE * (CLOSE_ZOOM if is_close else PLAY_ZOOM)


func set_level_width(width: float) -> void:
	_level_width = width


## Moves there at once.
func snap_to(target: Vector2) -> void:
	_ahead = RESTING_AHEAD
	position = Vector2(_keep_inside(target.x + _ahead), _get_height(target.y))
	reset_physics_interpolation()


func follow(target: Vector2, speed: float, delta: float) -> void:
	if absf(speed) > 60.0:
		_ahead = lerpf(_ahead, speed * LOOK_AHEAD, 1.0 - exp(-delta * AHEAD_RATE))
	position.x = _keep_inside(lerpf(position.x, target.x + _ahead, 1.0 - exp(-delta * FOLLOW_RATE)))
	position.y = lerpf(position.y, _get_height(target.y), 1.0 - exp(-delta * CLIMB_RATE))


## [param strength] is the largest displacement in pixels.
func shake(strength: float) -> void:
	if shake_enabled:
		_shake = maxf(_shake, strength)


func _physics_process(delta: float) -> void:
	if _shake > 0.0:
		_shake = maxf(_shake - SHAKE_FADE * delta, 0.0)
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake


func _get_height(feet: float) -> float:
	if _is_close:
		return CLOSE_Y
	var half: float = get_viewport_rect().size.y * 0.5 / zoom.y
	if half * 2.0 >= Playfield.SCREEN.y:
		return Playfield.SCREEN.y * 0.5
	var lowest: float = Playfield.SCREEN.y - half
	var climbed: float = Playfield.FLOOR_ROW * Playfield.CELL - feet - CLIMB_FREE
	return clampf(lowest - maxf(climbed, 0.0), half, lowest)


## Shows nothing beyond the ends of the level. A level narrower than the screen is centred.
func _keep_inside(x: float) -> float:
	var half: float = get_viewport_rect().size.x * 0.5 / zoom.x
	if _level_width <= half * 2.0:
		return _level_width * 0.5
	return clampf(x, half, _level_width - half)

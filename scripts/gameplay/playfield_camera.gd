class_name PlayfieldCamera
extends Camera2D
## Follows the player and looks ahead in the running direction. It never shows anything above or below the level.
##
## It moves like a camera on a dolly: it needs a moment to get going and to stop. A blow shakes it in one direction and
## lets it swing out, a hard landing makes it dip, and when something has caught the hero it moves closer.

## A shake loses this share of its strength per second.
const SHAKE_FADE: float = 9.0
const DIP_FADE: float = 9.0
const WATCH_ZOOM: float = 1.12
const ZOOM_RATE: float = 2.6
const FOLLOW_RATE: float = 6.0
## Seconds of running shown in advance.
const WATCH_RATE: float = 4.5
const LOOK_AHEAD: float = 0.62
## How much of that is left during a chase.
const CHASE_SHARE: float = 0.3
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
## Something hunts the hero from behind. The camera looks less far ahead, so that both are in the picture.
var is_chased: bool = false

var _shake: float = 0.0
var _shake_time: float = 0.0
var _dip: float = 0.0
## How fast the camera is moving sideways. It follows the hero as a damped spring does.
var _pace: float = 0.0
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
	_pace = 0.0
	zoom = Vector2.ONE * (CLOSE_ZOOM if _is_close else PLAY_ZOOM)
	position = Vector2(_keep_inside(target.x + _ahead), _get_height(target.y))
	reset_physics_interpolation()


func follow(target: Vector2, speed: float, delta: float) -> void:
	if absf(speed) > 60.0:
		_ahead = lerpf(_ahead, speed * LOOK_AHEAD * (CHASE_SHARE if is_chased else 1.0), 1.0 - exp(-delta * AHEAD_RATE))
	# A spring without overshoot: the camera gathers speed and settles, instead of jumping to a new speed.
	var wanted: float = target.x + _ahead
	# It is damped against the speed of the hero, not against standing still, or it would trail behind a runner
	# and show less of what lies ahead.
	_pace += ((wanted - position.x) * FOLLOW_RATE * FOLLOW_RATE - 2.0 * FOLLOW_RATE * (_pace - speed)) * delta
	position.x = _keep_inside(position.x + _pace * delta)
	position.y = lerpf(position.y, _get_height(target.y), 1.0 - exp(-delta * CLIMB_RATE))
	_zoom_to(CLOSE_ZOOM if _is_close else PLAY_ZOOM, delta)


## Glides over to something worth seeing.
func watch(target: Vector2, delta: float) -> void:
	var share: float = 1.0 - exp(-delta * WATCH_RATE)
	_pace = 0.0
	position.x = lerpf(position.x, _keep_inside(target.x), share)
	position.y = lerpf(position.y, _get_height(target.y), share)
	_zoom_to(PLAY_ZOOM * WATCH_ZOOM, delta)


## [param strength] is the largest displacement in pixels.
func shake(strength: float) -> void:
	if shake_enabled:
		_shake = maxf(_shake, strength)


## A hard landing: the picture gives way a little and comes back.
func dip(strength: float) -> void:
	if shake_enabled:
		_dip = maxf(_dip, strength)


func _physics_process(delta: float) -> void:
	if _shake <= 0.0 and _dip <= 0.0:
		offset = Vector2.ZERO
		return
	_shake_time += delta
	_shake *= exp(-SHAKE_FADE * delta)
	_dip *= exp(-DIP_FADE * delta)
	if _shake < 0.15:
		_shake = 0.0
	if _dip < 0.15:
		_dip = 0.0
	# Waves of different lengths, not noise: the picture swings, it does not flicker.
	var swing := Vector2(sin(_shake_time * 61.0) + 0.6 * sin(_shake_time * 37.0 + 1.3), sin(_shake_time * 53.0 + 0.7) + 0.6 * sin(_shake_time * 29.0))
	offset = swing * 0.62 * _shake + Vector2(0.0, _dip)


func _zoom_to(wanted: float, delta: float) -> void:
	zoom = Vector2.ONE * lerpf(zoom.x, wanted, 1.0 - exp(-delta * ZOOM_RATE))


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

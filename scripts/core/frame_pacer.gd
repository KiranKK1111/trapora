class_name FramePacer
extends Node
## Keeps the pictures evenly spaced. A screen that shows 120 pictures a second is only smooth if the game draws 120:
## if it draws 80 or 100, the time between two pictures changes all the time, and that is seen as stutter. A device that
## cannot keep up with its screen therefore draws every second picture of it, which it can do steadily.

signal limited(pictures: int)

## Screens slower than this need no help.
const FAST_SCREEN: float = 75.0
## Below this share of what the screen shows, the device does not keep up.
const KEEPING_UP: float = 0.88
## Half the pictures of the screen are only worth it if they are still at least this many.
const SLOWEST_LIMIT: int = 55
const WINDOW: float = 3.0
const SLOW_WINDOWS: int = 2
## A longer frame is a pause, such as loading, and says nothing about speed.
const LONGEST_FRAME: float = 0.3

## Pictures per second of the screen. Tests set it.
var refresh: float = 0.0
## The limit in use, or 0 for none.
var limit: int = 0

var _frames: int = 0
var _time: float = 0.0
var _slow: int = 0


func _init() -> void:
	set_process(false)


func start() -> void:
	if refresh <= 0.0:
		refresh = DisplayServer.screen_get_refresh_rate()
	_frames = 0
	_time = 0.0
	set_process(limit == 0 and refresh >= FAST_SCREEN)


func stop() -> void:
	set_process(false)


func _process(delta: float) -> void:
	watch(delta)


## Counts one drawn frame.
func watch(delta: float) -> void:
	if limit != 0 or delta > LONGEST_FRAME:
		return
	_frames += 1
	_time += delta
	if _time < WINDOW:
		return
	var wanted: int = choose_limit(refresh, _frames / _time)
	_slow = _slow + 1 if wanted != 0 else 0
	_frames = 0
	_time = 0.0
	if _slow >= SLOW_WINDOWS:
		limit = wanted
		Engine.max_fps = limit
		stop()
		limited.emit(limit)


## Gives the screen its full speed back, for a new try with other graphics.
func release() -> void:
	limit = 0
	_slow = 0
	Engine.max_fps = 0


## How many pictures a second to draw on a screen that shows [param screen] of them, when the device reached
## [param reached]: 0 for as many as it can, or half of what the screen shows.
static func choose_limit(screen: float, reached: float) -> int:
	if screen < FAST_SCREEN or reached >= screen * KEEPING_UP:
		return 0
	var half: int = roundi(screen / 2.0)
	return half if half >= SLOWEST_LIMIT else 0

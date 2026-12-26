class_name FrameWatch
extends Node
## Finds out during play whether the device is fast enough for the beautiful light effects.

signal judged(is_fast: bool)

## Frames per second below which the game does not feel smooth.
const SMOOTH_RATE: float = 48.0
const WINDOW: float = 5.0
## So many windows of the same kind in a row decide.
const SLOW_WINDOWS: int = 2
const FAST_WINDOWS: int = 6
## A longer frame is a pause, such as loading or a visit to another app, and says nothing about speed.
const LONGEST_FRAME: float = 0.3

var _frames: int = 0
var _time: float = 0.0
var _slow: int = 0
var _fast: int = 0


func _init() -> void:
	set_process(false)


func start() -> void:
	_frames = 0
	_time = 0.0
	_slow = 0
	_fast = 0
	set_process(true)


func stop() -> void:
	set_process(false)


func _process(delta: float) -> void:
	if delta > LONGEST_FRAME:
		return
	_frames += 1
	_time += delta
	if _time < WINDOW:
		return
	var is_slow: bool = _frames / _time < SMOOTH_RATE
	_slow = _slow + 1 if is_slow else 0
	_fast = 0 if is_slow else _fast + 1
	_frames = 0
	_time = 0.0
	if _slow >= SLOW_WINDOWS or _fast >= FAST_WINDOWS:
		stop()
		judged.emit(_fast > 0)

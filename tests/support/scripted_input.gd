class_name ScriptedInput
extends PlayerInputSource
## Input controlled by a test. Can also run a simple bot that jumps at given positions.

var axis: float = 0.0
var jump_held: bool = false

var _press_queued: bool = false
var _bot_player: PlayerController
var _bot_jumps: Array[float] = []


func press_jump() -> void:
	jump_held = true
	_press_queued = true


## Runs right and jumps, fully held, each time the player passes the next x position.
func run_right_jumping_at(player: PlayerController, positions: Array[float]) -> void:
	axis = 1.0
	_bot_player = player
	_bot_jumps = positions.duplicate()


func poll() -> PlayerIntent:
	if _bot_player != null and not _bot_jumps.is_empty() and _bot_player.position.x >= _bot_jumps[0]:
		_bot_jumps.pop_front()
		press_jump()
	var intent := PlayerIntent.new(axis, _press_queued, jump_held)
	_press_queued = false
	return intent

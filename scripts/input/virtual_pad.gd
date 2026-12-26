class_name VirtualPad
extends PlayerInputSource
## Holds the state of the on-screen controls between touch events and physics steps.

var axis: float = 0.0

var _jump_held: bool = false
var _jump_queued: bool = false


func press_jump() -> void:
	_jump_held = true
	_jump_queued = true


func release_jump() -> void:
	_jump_held = false


func clear() -> void:
	axis = 0.0
	_jump_held = false
	_jump_queued = false


## A tap that starts and ends between two steps is still reported once.
func poll() -> PlayerIntent:
	var intent := PlayerIntent.new(axis, _jump_queued, _jump_held)
	_jump_queued = false
	return intent

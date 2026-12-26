class_name ActionInputSource
extends PlayerInputSource
## Reads the project's input actions. Used for keyboards during development.

const WALK_AXIS: float = 0.4


func poll() -> PlayerIntent:
	var axis: float = Input.get_axis(&"move_left", &"move_right")
	if Input.is_action_pressed(&"walk"):
		axis *= WALK_AXIS
	return PlayerIntent.new(axis, Input.is_action_just_pressed(&"jump"), Input.is_action_pressed(&"jump"))

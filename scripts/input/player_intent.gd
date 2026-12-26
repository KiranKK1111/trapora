class_name PlayerIntent
extends RefCounted
## What the player asked for during one physics step.

## -1 (full left) to 1 (full right).
var axis: float
## True only on the step in which jump was pressed.
var jump_pressed: bool
var jump_held: bool


func _init(p_axis: float = 0.0, p_jump_pressed: bool = false, p_jump_held: bool = false) -> void:
	axis = clampf(p_axis, -1.0, 1.0)
	jump_pressed = p_jump_pressed
	jump_held = p_jump_held or p_jump_pressed

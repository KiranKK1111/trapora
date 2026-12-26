class_name ControlConfiguration
extends Resource
## The player's touch control preferences.

enum Scheme {
	BUTTONS, ## Fixed left and right buttons.
	FLOATING_STICK, ## A stick that appears where the thumb lands. Small tilts walk.
}

@export var scheme: Scheme = Scheme.BUTTONS
@export var left_handed: bool = false
@export var haptics_enabled: bool = true
@export_range(0.7, 1.6, 0.05) var size_scale: float = 1.0
@export_range(0.1, 1.0, 0.05) var opacity: float = 0.55
## Moves a control away from its corner, inward and upward.
@export var steer_offset: Vector2 = Vector2.ZERO
@export var jump_offset: Vector2 = Vector2.ZERO

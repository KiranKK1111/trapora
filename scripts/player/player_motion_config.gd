class_name PlayerMotionConfig
extends Resource
## Tunable movement values. Distances are in pixels, times in seconds.

@export_group("Running")
@export var run_speed: float = 420.0
## Speeds up to this count as walking. Affects animation only.
@export var walk_speed: float = 200.0
@export var ground_acceleration: float = 4200.0
@export var ground_deceleration: float = 5200.0
@export var air_acceleration: float = 3000.0
@export var air_deceleration: float = 2200.0

@export_group("Jumping")
@export var jump_height: float = 165.0
@export var time_to_apex: float = 0.36
@export var fall_gravity_scale: float = 1.35
@export var max_fall_speed: float = 1100.0
## Upward speed kept when jump is released early.
@export_range(0.0, 1.0) var jump_cut: float = 0.45

@export_group("Forgiveness")
## A jump still works this long after walking off an edge.
@export var coyote_time: float = 0.09
## A jump pressed this long before landing still happens.
@export var jump_buffer_time: float = 0.11


func get_rise_gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


## Launch speed that reaches exactly [member jump_height] when motion advances in steps of [param delta].
func get_jump_speed(delta: float) -> float:
	var gravity: float = get_rise_gravity()
	return gravity * (sqrt(delta * delta * 0.25 + 2.0 * jump_height / gravity) - delta * 0.5)

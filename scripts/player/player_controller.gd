class_name PlayerController
extends Node2D
## The player on screen. It follows the simulation and reports what the player does. The origin is at the feet.

signal spawned
signal state_changed(state: PlayerStateMachine.State)
signal jumped
signal landed(impact_speed: float)
signal died(cause: StringName)

@export var config: PlayerMotionConfig

var velocity: Vector2 = Vector2.ZERO
## What food currently does, for the view. Times are the seconds left.
var has_shield: bool = false
var star_time: float = 0.0
var float_time: float = 0.0
var recovery_time: float = 0.0

var _on_floor: bool = true
var _states := PlayerStateMachine.new()


func _ready() -> void:
	assert(config != null, "PlayerController needs a PlayerMotionConfig")
	_states.changed.connect(state_changed.emit)


func spawn_at(feet: Vector2) -> void:
	position = feet
	velocity = Vector2.ZERO
	_on_floor = true
	_states.reset()
	reset_physics_interpolation()
	spawned.emit()


## Shows the result of one simulation step.
func follow(probe: PlayerProbe, has_jumped: bool, landing_speed: float, delta: float) -> void:
	if is_dead():
		return
	var was_on_floor: bool = _on_floor
	position = probe.feet
	velocity = probe.velocity
	_on_floor = probe.on_floor
	_states.update(velocity, _on_floor, config.walk_speed, delta)
	if has_jumped:
		jumped.emit()
	if _on_floor and not was_on_floor:
		landed.emit(landing_speed)


func show_perks(shield: bool, star: float, floating: float, recovery: float) -> void:
	has_shield = shield
	star_time = star
	float_time = floating
	recovery_time = recovery


func die(cause: StringName) -> void:
	if is_dead():
		return
	velocity = Vector2.ZERO
	_states.die()
	died.emit(cause)


func celebrate() -> void:
	if not is_dead():
		_states.win()


func is_on_floor() -> bool:
	return _on_floor


func is_dead() -> bool:
	return get_state() == PlayerStateMachine.State.DEAD


func get_state() -> PlayerStateMachine.State:
	return _states.state

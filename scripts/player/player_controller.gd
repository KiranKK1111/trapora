class_name PlayerController
extends Node2D
## The player on screen. It follows the simulation and reports what the player does. The origin is at the feet.

signal spawned
signal hero_changed
signal air_changed
signal state_changed(state: PlayerStateMachine.State)
signal jumped
signal landed(impact_speed: float)
signal died(cause: StringName)
## Something sent the hero flying head over heels.
signal tumbled

@export var config: PlayerMotionConfig

var velocity: Vector2 = Vector2.ZERO
## The looks. Can be changed at any time.
@export var hero: HeroDefinition:
	set(value):
		hero = value
		hero_changed.emit()
## The light of the world the hero is in.
var air := Color.WHITE:
	set(value):
		air = value
		air_changed.emit()
## Set while something has got hold of the hero, otherwise null.
var prey: Prey
## What food currently does, for the view.
var perks := PlayerPerks.new()
## During the star rush: whether light carries the player instead of ground.
var is_on_light: bool = false
var in_water: bool = false
## How large the hero is drawn. A joke, the rules never change.
var joke_size: float = 1.0

var _on_floor: bool = true
var _states := PlayerStateMachine.new()


func _ready() -> void:
	assert(config != null, "PlayerController needs a PlayerMotionConfig")
	_states.changed.connect(state_changed.emit)


func spawn_at(feet: Vector2) -> void:
	prey = null
	position = feet
	velocity = Vector2.ZERO
	_on_floor = true
	in_water = false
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
	in_water = probe.in_water
	_states.update(velocity, _on_floor, config.walk_speed, delta, in_water)
	if has_jumped:
		jumped.emit()
	if _on_floor and not was_on_floor:
		landed.emit(landing_speed)


func die(cause: StringName) -> void:
	if is_dead():
		return
	velocity = Vector2.ZERO
	_states.die()
	died.emit(cause)


## Sends the hero head over heels. Only for the eye.
func tumble() -> void:
	tumbled.emit()


func celebrate() -> void:
	if not is_dead():
		_states.win()


func is_swimming() -> bool:
	return in_water and not _on_floor


func is_on_floor() -> bool:
	return _on_floor


func is_dead() -> bool:
	return get_state() == PlayerStateMachine.State.DEAD


func get_state() -> PlayerStateMachine.State:
	return _states.state

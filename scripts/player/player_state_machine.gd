class_name PlayerStateMachine
extends RefCounted
## Names what the player is doing, for animation and sound. It never influences movement.

signal changed(state: State)

enum State { IDLE, WALK, RUN, JUMP, FALL, LAND, SWIM, DEAD, VICTORY }

const LAND_TIME: float = 0.1
const MOVING_SPEED: float = 10.0

var state: State = State.IDLE

var _land_left: float = 0.0
var _was_on_floor: bool = true


func reset() -> void:
	_land_left = 0.0
	_was_on_floor = true
	_change(State.IDLE)


func die() -> void:
	_change(State.DEAD)


func win() -> void:
	_change(State.VICTORY)


func update(velocity: Vector2, on_floor: bool, walk_speed: float, delta: float, in_water: bool = false) -> void:
	if state == State.DEAD or state == State.VICTORY:
		return
	_land_left = LAND_TIME if on_floor and not _was_on_floor else maxf(_land_left - delta, 0.0)
	_was_on_floor = on_floor
	_change(State.SWIM if in_water and not on_floor else _locomotion(velocity, on_floor, walk_speed))


func _locomotion(velocity: Vector2, on_floor: bool, walk_speed: float) -> State:
	if not on_floor:
		return State.JUMP if velocity.y < 0.0 else State.FALL
	if _land_left > 0.0:
		return State.LAND
	var speed: float = absf(velocity.x)
	if speed < MOVING_SPEED:
		return State.IDLE
	return State.WALK if speed <= walk_speed else State.RUN


func _change(next: State) -> void:
	if next != state:
		state = next
		changed.emit(state)

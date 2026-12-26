extends GutTest

const DELTA: float = 1.0 / 60.0
const WALK_SPEED: float = 200.0

var _states: PlayerStateMachine


func before_each() -> void:
	_states = PlayerStateMachine.new()


func _state_after(velocity: Vector2, on_floor: bool) -> PlayerStateMachine.State:
	_states.update(velocity, on_floor, WALK_SPEED, DELTA)
	return _states.state


func test_locomotion_states() -> void:
	assert_eq(_state_after(Vector2.ZERO, true), PlayerStateMachine.State.IDLE)
	assert_eq(_state_after(Vector2(-150, 0), true), PlayerStateMachine.State.WALK)
	assert_eq(_state_after(Vector2(400, 0), true), PlayerStateMachine.State.RUN)
	assert_eq(_state_after(Vector2(400, -500), false), PlayerStateMachine.State.JUMP)
	assert_eq(_state_after(Vector2(400, 100), false), PlayerStateMachine.State.FALL)


func test_landing_is_brief() -> void:
	_state_after(Vector2(0, 100), false)
	assert_eq(_state_after(Vector2.ZERO, true), PlayerStateMachine.State.LAND)
	for index: int in 8:
		_state_after(Vector2.ZERO, true)
	assert_eq(_states.state, PlayerStateMachine.State.IDLE)


func test_death_lasts_until_reset() -> void:
	_states.die()
	assert_eq(_state_after(Vector2(400, 0), true), PlayerStateMachine.State.DEAD)
	_states.reset()
	assert_eq(_states.state, PlayerStateMachine.State.IDLE)


func test_in_water_everything_is_swimming_except_standing_and_walking_on_the_ground() -> void:
	_states.update(Vector2(100.0, -200.0), false, WALK_SPEED, DELTA, true)
	assert_eq(_states.state, PlayerStateMachine.State.SWIM)
	_states.update(Vector2(100.0, 0.0), true, WALK_SPEED, DELTA, true)
	assert_ne(_states.state, PlayerStateMachine.State.SWIM)

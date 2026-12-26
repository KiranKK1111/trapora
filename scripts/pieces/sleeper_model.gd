class_name SleeperModel
extends PieceModel
## Ground that is the back of a sleeping giant. Woken by footsteps, it stands up and carries the player across the pit.

enum State { ASLEEP, RISING, WALKING, SITTING, SINKING, RETURNING }

## Falls asleep again before it has arrived, and sinks.
const LAZY := &"lazy"
const LIFT: float = 60.0
const RISE_SPEED: float = 150.0
const WALK_SPEED: float = 230.0
const SINK_SPEED: float = 95.0
const STEP_TIME: float = 0.36
const DEPTH: float = 620.0
const PATIENCE: float = 2.0

var state: State
var time: float
## How far it has walked and how high it stands, in pixels.
var walked: float
var lift: float


func reset() -> void:
	state = State.ASLEEP
	time = 0.0
	walked = 0.0
	lift = 0.0
	_place()


## travel.x is the way in cells.
func step(player: PlayerProbe, delta: float) -> void:
	var goal: float = spec.travel.x * Playfield.CELL
	time += delta
	match state:
		State.ASLEEP:
			if player.is_standing_on(rect):
				_enter(State.RISING)
				event = &"wake"
		State.RISING:
			lift = move_toward(lift, LIFT, RISE_SPEED * delta)
			if lift == LIFT:
				_enter(State.WALKING)
		State.WALKING:
			walked = move_toward(walked, goal, WALK_SPEED * delta)
			if time >= STEP_TIME:
				time = 0.0
				event = &"giant_step"
			if walked == goal:
				_enter(State.SINKING if spec.variant == LAZY else State.SITTING)
				if spec.variant == LAZY:
					event = &"snore"
		State.SITTING:
			lift = move_toward(lift, 0.0, RISE_SPEED * delta)
			if player.is_standing_on(rect) or player.feet.x > rect.position.x:
				time = 0.0
			elif time >= PATIENCE:
				_enter(State.RETURNING)
		State.SINKING:
			lift = move_toward(lift, -DEPTH, SINK_SPEED * delta * (1.0 + time))
			if lift == -DEPTH:
				_enter(State.RETURNING)
		State.RETURNING:
			var way: float = LIFT if spec.variant != LAZY else -DEPTH
			lift = move_toward(lift, way if walked > 0.0 else 0.0, RISE_SPEED * 3.0 * delta)
			if lift == way:
				walked = move_toward(walked, 0.0, WALK_SPEED * 2.0 * delta)
			if walked == 0.0 and lift == 0.0:
				_enter(State.ASLEEP)
	_place()


func copy_state(from: PieceModel) -> void:
	var other: SleeperModel = from
	state = other.state
	time = other.time
	walked = other.walked
	lift = other.lift
	_place()


func is_solid() -> bool:
	return true


func is_awake() -> bool:
	return state != State.ASLEEP and state != State.SINKING


func get_state_key() -> int:
	return (state * 1000 + int(walked / 30.0)) * 100 + int(lift / 20.0)


func _enter(next: State) -> void:
	state = next
	time = 0.0


func _place() -> void:
	rect = Playfield.to_pixels(spec.cells)
	rect.position += Vector2(walked, -lift)

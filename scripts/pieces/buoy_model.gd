class_name BuoyModel
extends PieceModel
## Something to stand on that does not stay where it is: a balloon that carries the player up until it bursts, or
## quicksand that swallows whoever lingers.

enum State { WAITING, MOVING, GONE }

const SAND := &"sand"
const RISE_SPEED: float = 135.0
const SINK_SPEED: float = 82.0
const RETURN_SPEED: float = 70.0
const GONE_TIME: float = 1.8
const HEIGHT: float = 40.0

var state: State
var time: float
## How far it is from its place, in pixels. Upwards for a balloon, downwards for sand.
var shift: float


## travel.y is the way until it bursts or swallows, in cells.
func reset() -> void:
	state = State.WAITING
	time = 0.0
	shift = 0.0
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	var is_stood_on: bool = player.is_standing_on(rect)
	if is_sand():
		if is_stood_on and shift == 0.0:
			event = &"sink"
		shift = maxf(shift + (SINK_SPEED if is_stood_on else -RETURN_SPEED) * delta, 0.0)
	else:
		match state:
			State.WAITING:
				if is_stood_on:
					_enter(State.MOVING)
					event = &"lift"
			State.MOVING:
				shift += RISE_SPEED * delta
				if shift >= absi(spec.travel.y) * Playfield.CELL:
					_enter(State.GONE)
					event = &"pop"
			State.GONE:
				if time >= GONE_TIME:
					shift = 0.0
					_enter(State.WAITING)
	_place()


func is_sand() -> bool:
	return spec.variant == SAND


func copy_state(from: PieceModel) -> void:
	var other: BuoyModel = from
	state = other.state
	time = other.time
	shift = other.shift
	rect = other.rect


func is_solid() -> bool:
	return state != State.GONE and (not is_sand() or shift < absi(spec.travel.y) * Playfield.CELL)


func get_state_key() -> int:
	return state * 1000 + int(shift / 22.0) + (int(time * 5.0) * 50 if state == State.GONE else 0)


func _place() -> void:
	rect = Playfield.to_pixels(spec.cells)
	if is_sand():
		rect.position.y += shift
	else:
		rect.position.y -= shift
		rect.size.y = HEIGHT


func _enter(next: State) -> void:
	state = next
	time = 0.0

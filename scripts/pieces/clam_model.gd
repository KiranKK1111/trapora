class_name ClamModel
extends PieceModel
## A giant clam with a pearl. Quick hands get rich, slow ones get eaten.

enum State { OPEN, SNAPPING, SHUT }

const SNAP_TIME: float = 0.34
const SHUT_TIME: float = 1.8
const HEIGHT: float = 62.0
const PEARL := &"pearl"

var state: State
var time: float
var has_pearl: bool


func reset() -> void:
	state = State.OPEN
	time = 0.0
	has_pearl = true
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(area.position.x + 14.0, area.end.y - HEIGHT, area.size.x - 28.0, HEIGHT)


func step(_player: PlayerProbe, delta: float) -> void:
	time += delta
	if state == State.SNAPPING and time >= SNAP_TIME:
		_enter(State.SHUT)
		event = &"snap"
	elif state == State.SHUT and time >= SHUT_TIME:
		_enter(State.OPEN)


func copy_state(from: PieceModel) -> void:
	var other: ClamModel = from
	state = other.state
	time = other.time
	has_pearl = other.has_pearl


func touch(_player: PlayerProbe) -> Contact:
	match state:
		State.OPEN:
			_enter(State.SNAPPING)
			event = &"stir"
			if has_pearl:
				has_pearl = false
				event = &"bounty_small"
				reward = PEARL
				return Contact.COLLECT
		State.SHUT:
			# Its shells only hurt while they close.
			return Contact.KILL if time < 0.12 else Contact.NONE
	return Contact.NONE


func get_state_key() -> int:
	return state * 100 + (int(time * 8.0) if state != State.OPEN else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0

class_name EelModel
extends PieceModel
## An eel in its den. It peeks out when somebody swims by, and then it bites.

enum State { HIDDEN, PEEKING, OUT, RESTING }

const TRIGGER_DISTANCE: float = 150.0
const PEEK_TIME: float = 0.5
const OUT_TIME: float = 0.9
const REST_TIME: float = 1.2
const SPEED: float = 900.0
const THICKNESS: float = 46.0
const PEEK_LENGTH: float = 26.0

var state: State
var time: float
## How far it reaches out of its den, in pixels.
var length: float


## The cell is the den, and the travel tells how far and where to it bites. Only up or down.
func reset() -> void:
	state = State.HIDDEN
	time = 0.0
	length = 0.0
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.HIDDEN:
			length = maxf(length - SPEED * delta, 0.0)
			if absf(player.feet.x - rect.get_center().x) < TRIGGER_DISTANCE:
				_enter(State.PEEKING)
				event = &"stir"
		State.PEEKING:
			length = PEEK_LENGTH
			if time >= PEEK_TIME:
				_enter(State.OUT)
				event = &"bite"
		State.OUT:
			length = minf(length + SPEED * delta, absf(spec.travel.y) * Playfield.CELL)
			if time >= OUT_TIME:
				_enter(State.RESTING)
		State.RESTING:
			length = maxf(length - SPEED * 0.5 * delta, 0.0)
			if time >= REST_TIME:
				_enter(State.HIDDEN)
	_place()


func copy_state(from: PieceModel) -> void:
	var other: EelModel = from
	state = other.state
	time = other.time
	length = other.length
	_place()


func overlaps(player: Rect2) -> bool:
	return length > PEEK_LENGTH and rect.grow(-6.0).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return state * 100 + (int(time * 6.0) if state != State.HIDDEN else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0


func _place() -> void:
	var den: Rect2 = Playfield.to_pixels(spec.cells)
	var x: float = den.get_center().x - THICKNESS * 0.5
	rect = Rect2(x, den.end.y - length, THICKNESS, length) if spec.travel.y < 0 else Rect2(x, den.position.y, THICKNESS, length)

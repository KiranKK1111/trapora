class_name CrumblerModel
extends PieceModel
## A platform that gives way shortly after someone steps on it, and grows back later.

enum State { WHOLE, SHAKING, GONE }

const HOLD_TIME: float = 0.5
const GONE_TIME: float = 2.4

var state: State
var time: float


func reset() -> void:
	state = State.WHOLE
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)
	rect.size.y = Playfield.CELL * 0.6


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.WHOLE:
			if player.is_standing_on(rect):
				_enter(State.SHAKING)
				event = &"crumble"
		State.SHAKING:
			if time >= HOLD_TIME:
				_enter(State.GONE)
		State.GONE:
			if time >= GONE_TIME and not rect.grow(4.0).intersects(player.get_rect()):
				_enter(State.WHOLE)


func copy_state(from: PieceModel) -> void:
	var other: CrumblerModel = from
	state = other.state
	time = other.time


func is_solid() -> bool:
	return state != State.GONE


func get_state_key() -> int:
	return state * 100 + (int(time * 5.0) if state != State.WHOLE else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0

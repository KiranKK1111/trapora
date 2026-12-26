class_name PuncherModel
extends PieceModel
## A door with a boxing glove inside. It sends whoever comes close flying, or waits until they have walked past.

enum State { SHUT, OPENING, PUNCHING, HOLDING, LIMP }

const LATE := &"late"
const OPEN_TIME: float = 0.16
const PUNCH_TIME: float = 0.09
const HOLD_TIME: float = 0.35
const GLOVE := Vector2(54.0, 46.0)
const KICK: float = 820.0
const HOP: float = 520.0

var state: State
var time: float
var _has_hit: bool


func reset() -> void:
	state = State.SHUT
	time = 0.0
	_has_hit = false
	rect = Playfield.to_pixels(spec.cells)


## travel.x is the way of the glove in cells, with its direction.
func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.SHUT:
			var ahead: float = player.feet.x - rect.get_center().x
			var is_met: bool = ahead > spec.reach and ahead < spec.reach + 120.0 if spec.variant == LATE else absf(ahead) < spec.reach
			if is_met and player.feet.y > rect.position.y:
				_enter(State.OPENING)
		State.OPENING:
			if time >= OPEN_TIME:
				_enter(State.PUNCHING)
				event = &"punch"
		State.PUNCHING:
			if time >= PUNCH_TIME:
				_enter(State.HOLDING)
		State.HOLDING:
			if time >= HOLD_TIME:
				_enter(State.LIMP)


func copy_state(from: PieceModel) -> void:
	var other: PuncherModel = from
	state = other.state
	time = other.time
	_has_hit = other._has_hit


func overlaps(player: Rect2) -> bool:
	return not _has_hit and (state == State.PUNCHING or state == State.HOLDING) and get_glove().intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	_has_hit = true
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return HOP


func get_kick() -> float:
	return KICK * signf(spec.travel.x)


func get_state_key() -> int:
	return state * 100 + (int(time * 10.0) if state in [State.OPENING, State.PUNCHING, State.HOLDING] else 0)


## How far the glove is out, from 0 to 1.
func get_extension() -> float:
	match state:
		State.PUNCHING:
			return clampf(time / PUNCH_TIME, 0.0, 1.0)
		State.HOLDING:
			return 1.0
		State.LIMP:
			return maxf(1.0 - time * 2.0, 0.4)
	return 0.0


## Everything between the door and the tip of the glove, so that nobody slips behind it.
func get_glove() -> Rect2:
	var middle := Vector2(rect.get_center().x, rect.end.y - 40.0)
	var tip: float = middle.x + spec.travel.x * Playfield.CELL * get_extension()
	return Rect2(minf(middle.x, tip), middle.y - GLOVE.y * 0.5, absf(tip - middle.x), GLOVE.y)


func _enter(next: State) -> void:
	state = next
	time = 0.0

class_name LauncherModel
extends PieceModel
## A loaded spring plate. It makes jumps possible that nobody could do alone, not always in the expected direction.

enum State { READY, LOADED, FIRED }

const LATE := &"late" ## Does nothing at first. Then it does.
const BACK := &"back" ## Throws back to where the player came from.
const HIGH := &"high" ## Straight up.
const LOAD_TIME: float = 0.1
const LATE_TIME: float = 0.8
const REST_TIME: float = 0.7
const THROW: float = 1500.0
const KICK: float = 1100.0
const HIGH_THROW: float = 1680.0
const BACK_THROW: float = 900.0
const BACK_KICK: float = -820.0
const HEIGHT: float = 26.0

var state: State
## Seconds in the current state.
var time: float


func reset() -> void:
	state = State.READY
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)
	rect = Rect2(rect.position.x + 10.0, rect.end.y - HEIGHT, rect.size.x - 20.0, HEIGHT)


func step(_player: PlayerProbe, delta: float) -> void:
	time += delta
	if state == State.LOADED and time >= (LATE_TIME if spec.variant == LATE else LOAD_TIME):
		state = State.FIRED
		time = 0.0
		event = &"launch"
	elif state == State.FIRED and time >= REST_TIME:
		state = State.READY


func copy_state(from: PieceModel) -> void:
	state = (from as LauncherModel).state
	time = (from as LauncherModel).time


func touch(player: PlayerProbe) -> Contact:
	if state == State.READY and player.velocity.y >= 0.0 and absf(player.feet.x - rect.get_center().x) < rect.size.x * 0.36:
		state = State.LOADED
		time = 0.0
		event = &"load"
	elif state == State.FIRED and time == 0.0:
		return Contact.BOUNCE
	return Contact.NONE


func get_bounce_speed() -> float:
	return HIGH_THROW if spec.variant == HIGH else (BACK_THROW if spec.variant == BACK else THROW)


func get_kick() -> float:
	return 0.0 if spec.variant == HIGH else (BACK_KICK if spec.variant == BACK else KICK)


func get_state_key() -> int:
	return state * 100 + (0 if state == State.READY else int(time * 12.0))

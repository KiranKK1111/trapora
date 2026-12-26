class_name CloudModel
extends PieceModel
## A small cloud in a bad mood. It follows the player, stops, crackles and strikes straight down.

enum State { IDLE, FOLLOWING, WARNING, STRIKING, CHEERFUL }

## Only wants to play: it makes a rainbow instead of lightning.
const KIND := &"kind"
const SIZE := Vector2(130.0, 62.0)
const SPEED: float = 330.0
const WARN_TIME: float = 0.55
const STRIKE_TIME: float = 0.26
const BOLT_WIDTH: float = 44.0

var state: State
var time: float


func reset() -> void:
	state = State.IDLE
	time = 0.0
	_put(_from_x + SIZE.x * 0.5)


## The cells are the area it guards, from the cloud down to the ground. The period is the time between two strikes.
func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	var is_inside: bool = player.feet.x > _from_x and player.feet.x < _to_x
	match state:
		State.IDLE:
			if is_inside:
				_enter(State.FOLLOWING)
				event = &"grumble"
		State.FOLLOWING, State.CHEERFUL:
			var goal: float = clampf(player.feet.x, _from_x + SIZE.x * 0.5, _to_x - SIZE.x * 0.5)
			_put(move_toward(rect.get_center().x, goal, SPEED * delta))
			if state == State.FOLLOWING and time >= spec.period * 0.1 and is_inside:
				_enter(State.WARNING)
				event = &"crackle"
		State.WARNING:
			if time >= WARN_TIME:
				_enter(State.CHEERFUL if spec.variant == KIND else State.STRIKING)
				event = &"rainbow" if spec.variant == KIND else &"zap"
		State.STRIKING:
			if time >= STRIKE_TIME:
				_enter(State.FOLLOWING)


func copy_state(from: PieceModel) -> void:
	state = (from as CloudModel).state
	time = (from as CloudModel).time
	rect = (from as CloudModel).rect


func overlaps(player: Rect2) -> bool:
	return state == State.STRIKING and get_bolt().intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return (state * 100 + (int(time * 6.0) if state != State.IDLE and state != State.CHEERFUL else 0)) * 100 + int((rect.position.x - _from_x) / 40.0)


func get_bolt() -> Rect2:
	return Rect2(rect.get_center().x - BOLT_WIDTH * 0.5, rect.end.y, BOLT_WIDTH, spec.cells.end.y * Playfield.CELL - rect.end.y)


func _put(x: float) -> void:
	rect = Rect2(Vector2(x - SIZE.x * 0.5, spec.cells.position.y * Playfield.CELL), SIZE)


func _enter(next: State) -> void:
	state = next
	time = 0.0

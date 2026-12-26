class_name BountyModel
extends PieceModel
## A hidden treasure chest. Some lie still once they are found, others have legs and no wish to be caught.

enum State { HIDDEN, POPPING, WAITING, LEAPING, GONE }

const LIVELY := &"lively"
const FOUND := &"bounty"
const CAUGHT := &"big_bounty"
const SIZE := Vector2(54.0, 46.0)
const POP_TIME: float = 0.4
## A lively chest rests this long between two leaps, and digs itself in again after the last one.
const REST_TIME: float = 0.5
const LEAP_TIME: float = 0.5
const LEAP_HEIGHT: float = 150.0
const LEAP_LENGTH: float = 210.0
const LEAPS: int = 6
const FEAR: float = 150.0

var state: State
var time: float
var leaps: int
var _home: Rect2
var _from: float
var _to: float


func reset() -> void:
	state = State.HIDDEN
	time = 0.0
	leaps = 0
	_home = Playfield.to_pixels(spec.cells)
	_from = _home.get_center().x
	_to = _from
	_place(_from, 0.0)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.HIDDEN:
			if _is_found(player):
				_enter(State.POPPING)
				event = &"bounty_show"
		State.POPPING:
			if time >= POP_TIME:
				_enter(State.WAITING)
		State.WAITING:
			if spec.variant == LIVELY and time >= REST_TIME:
				if leaps >= LEAPS:
					_enter(State.GONE)
					event = &"vanish"
				elif absf(player.feet.x - rect.get_center().x) < FEAR:
					_leap(player)
		State.LEAPING:
			var share: float = minf(time / LEAP_TIME, 1.0)
			_place(lerpf(_from, _to, share), 4.0 * LEAP_HEIGHT * share * (1.0 - share))
			if share == 1.0:
				_enter(State.WAITING)


## A lively chest notices everybody. The other kind only shows itself to somebody who jumps right above it.
func _is_found(player: PlayerProbe) -> bool:
	var distance: float = absf(player.feet.x - _home.get_center().x)
	return distance < 190.0 if spec.variant == LIVELY else not player.on_floor and distance < 40.0


## Away from the player, or over their head when there is no room left.
func _leap(player: PlayerProbe) -> void:
	_from = rect.get_center().x
	var way: float = 1.0 if player.feet.x < _from else -1.0
	if leaps % 3 == 2 or _from + way * LEAP_LENGTH > _home.end.x or _from + way * LEAP_LENGTH < _home.position.x:
		way = -way
	_to = clampf(_from + way * LEAP_LENGTH, _home.position.x + 30.0, _home.end.x - 30.0)
	leaps += 1
	_enter(State.LEAPING)
	event = &"run_away" if leaps % 2 == 1 else &""


func copy_state(from: PieceModel) -> void:
	var other: BountyModel = from
	state = other.state
	time = other.time
	leaps = other.leaps
	rect = other.rect
	_from = other._from
	_to = other._to


func overlaps(player: Rect2) -> bool:
	return (state == State.WAITING or state == State.LEAPING) and rect.intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	_enter(State.GONE)
	event = &"bounty"
	reward = CAUGHT if spec.variant == LIVELY else FOUND
	return Contact.COLLECT


func _place(x: float, height: float) -> void:
	rect = Rect2(Vector2(x - SIZE.x * 0.5, _home.end.y - SIZE.y - height), SIZE)


func _enter(next: State) -> void:
	state = next
	time = 0.0

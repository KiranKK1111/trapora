class_name PianoModel
extends PieceModel
## A shadow on the ground that follows the player. Then something heavy arrives.

enum State { IDLE, HUNTING, AIMING, FALLING, BROKEN, DONE }

## Not a piano at all, but a piece of the mountain.
const ROCK := &"rock"
const SIZE := Vector2(124.0, 92.0)
const SPEED: float = 760.0
## It aims at where the player will be in so many seconds, so running straight on is no help.
const LEAD: float = 0.55
const AIM_TIME: float = 0.42
const FALL_TIME: float = 0.2
const BROKEN_TIME: float = 0.9
const INSET: float = 12.0

var state: State
var time: float
## How many have come down.
var count: int


## The cells are the area it guards, down to the ground. The period is the time the shadow follows, the phase how many come.
func reset() -> void:
	state = State.IDLE
	time = 0.0
	count = 0
	_put(_from_x + SIZE.x * 0.5, 0.0)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	var middle: float = rect.get_center().x
	match state:
		State.IDLE:
			if player.feet.x > _from_x and player.feet.x < _to_x:
				_enter(State.HUNTING)
				_put(_get_aim(player), 0.0)
				event = &"whistle"
		State.HUNTING:
			_put(move_toward(middle, _get_aim(player), SPEED * delta), 0.0)
			if time >= spec.period * 0.1:
				_enter(State.AIMING)
		State.AIMING:
			if time >= AIM_TIME:
				_enter(State.FALLING)
		State.FALLING:
			_put(middle, minf(time / FALL_TIME, 1.0))
			if time >= FALL_TIME:
				_enter(State.BROKEN)
				count += 1
				event = &"piano"
		State.BROKEN:
			if time >= BROKEN_TIME:
				_enter(State.DONE if count >= spec.phase else State.HUNTING)
				_put(middle, 0.0)
				if state == State.HUNTING:
					event = &"whistle"


func copy_state(from: PieceModel) -> void:
	var other: PianoModel = from
	state = other.state
	time = other.time
	count = other.count
	rect = other.rect


func overlaps(player: Rect2) -> bool:
	return (state == State.FALLING or (state == State.BROKEN and time == 0.0)) and rect.grow_individual(-INSET, -INSET, -INSET, 0.0).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	if state == State.IDLE or state == State.DONE:
		return state
	return ((state * 10 + count) * 100 + int(time * 7.0)) * 100 + int((rect.position.x - _from_x) / 40.0)


func _get_aim(player: PlayerProbe) -> float:
	return clampf(player.feet.x + player.velocity.x * LEAD, _from_x + SIZE.x * 0.5, _to_x - SIZE.x * 0.5)


## [param share] is how far it has come down, from 0 to 1.
func _put(x: float, share: float) -> void:
	var floor_y: float = spec.cells.end.y * Playfield.CELL
	rect = Rect2(Vector2(x - SIZE.x * 0.5, lerpf(-SIZE.y * 2.0, floor_y - SIZE.y, share)), SIZE)


func _enter(next: State) -> void:
	state = next
	time = 0.0

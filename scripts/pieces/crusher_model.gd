class_name CrusherModel
extends PieceModel
## A sleeping stone face that slams down on whoever walks below, then climbs back up. Some only pretend.
## With a period it stops that many cells above the ground and says boo.

enum State { SLEEPING, FALLING, RESTING, RISING }

const GRAVITY: float = 3600.0
const REST_TIME: float = 0.7
const RISE_SPEED: float = 150.0

var state: State
var time: float
var _speed: float


func reset() -> void:
	state = State.SLEEPING
	time = 0.0
	_speed = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	var home: float = spec.cells.position.y * Playfield.CELL
	# travel.y is the number of cells between the stone and the floor.
	var floor_y: float = home + (spec.travel.y - spec.period) * Playfield.CELL
	match state:
		State.SLEEPING:
			if PieceTrigger.is_met(spec, rect, player) and player.feet.y > rect.end.y:
				_enter(State.FALLING)
		State.FALLING:
			_speed += GRAVITY * delta
			rect.position.y = minf(rect.position.y + _speed * delta, floor_y)
			if rect.position.y == floor_y:
				_speed = 0.0
				_enter(State.RESTING)
				event = &"boo" if is_joker() else &"slam"
		State.RESTING:
			if time >= REST_TIME:
				_enter(State.RISING)
		State.RISING:
			rect.position.y = maxf(rect.position.y - RISE_SPEED * delta, home)
			if rect.position.y == home:
				_enter(State.SLEEPING)


func copy_state(from: PieceModel) -> void:
	var other: CrusherModel = from
	state = other.state
	time = other.time
	rect = other.rect
	_speed = other._speed


func is_joker() -> bool:
	return spec.period > 0


func is_solid() -> bool:
	return state != State.FALLING


func touch(player: PlayerProbe) -> Contact:
	return Contact.KILL if state == State.FALLING and not is_joker() and player.feet.y > rect.get_center().y else Contact.NONE


func get_state_key() -> int:
	return state * 1000 + (0 if state == State.SLEEPING else int(rect.position.y / 40.0) * 10 + int(time * 5.0) % 10)


func _enter(next: State) -> void:
	state = next
	time = 0.0

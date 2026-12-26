class_name RollerModel
extends PieceModel
## A boulder that drops from the sky and rolls along its range: behind the player to give chase, or towards the player.

enum State { WAITING, FALLING, ROLLING, BROKEN }

## travel.x is the direction. A chasing boulder is large, one that comes from the front is small enough to jump over.
const CHASE_SIZE: float = 104.0
const FRONT_SIZE: float = 58.0
const CHASE_SPEED: float = 352.0
const FRONT_SPEED: float = 300.0
const DROP_HEIGHT: float = 700.0
const GRAVITY: float = 3000.0
const INSET: float = 10.0

var state: State
var _fall_speed: float
var _range: Rect2


func reset() -> void:
	state = State.WAITING
	_fall_speed = 0.0
	_range = Playfield.to_pixels(spec.cells)
	var size: float = get_size()
	var x: float = _range.position.x if is_chasing() else _range.end.x - size
	rect = Rect2(x, _range.end.y - size - DROP_HEIGHT, size, size)


func is_chasing() -> bool:
	return spec.travel.x >= 0


func get_size() -> float:
	return CHASE_SIZE if is_chasing() else FRONT_SIZE


func step(player: PlayerProbe, delta: float) -> void:
	match state:
		State.WAITING:
			if player.feet.x > _range.position.x + spec.reach and player.feet.x < _range.end.x:
				state = State.FALLING
				event = &"stir"
		State.FALLING:
			_fall_speed += GRAVITY * delta
			rect.position.y += _fall_speed * delta
			if rect.end.y >= _range.end.y:
				rect.position.y = _range.end.y - rect.size.y
				state = State.ROLLING
				event = &"slam"
		State.ROLLING:
			rect.position.x += (CHASE_SPEED if is_chasing() else -FRONT_SPEED) * delta
			if rect.end.x > _range.end.x or rect.position.x < _range.position.x:
				_break()


func copy_state(from: PieceModel) -> void:
	var other: RollerModel = from
	state = other.state
	rect = other.rect
	_fall_speed = other._fall_speed


func overlaps(player: Rect2) -> bool:
	return (state == State.FALLING or state == State.ROLLING) and rect.grow(-INSET).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func defeat() -> bool:
	_break()
	return true


func get_state_key() -> int:
	return state * 10000 + (int(rect.position.x / 30.0) if state == State.ROLLING else int(_fall_speed / 200.0))


func _break() -> void:
	state = State.BROKEN
	event = &"burst"

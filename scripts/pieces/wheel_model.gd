class_name WheelModel
extends PieceModel
## A spiked wheel. It looks harmless while it is small, but it does not stay small.

enum State { WAITING, FALLING, ROLLING, BROKEN }

## Comes from the front and leaps over whoever keeps running, instead of growing.
const HOP := &"hop"
const SMALL: float = 56.0
## A chasing wheel grows in these steps, and gets faster each time.
const CHASE_SIZES: Array[float] = [SMALL, 104.0, 156.0, 216.0]
const CHASE_SPEEDS: Array[float] = [330.0, 365.0, 395.0, 415.0]
const STEP_TIME: float = 0.85
## It hurries when the player gets farther ahead than this, so that it can always be seen and heard.
const LAG: float = 330.0
const HURRY: float = 3.0
const HURRY_SPEED: float = 640.0
## A wheel from the front grows once, just before it arrives.
const FRONT_SIZE: float = 116.0
const FRONT_SPEED: float = 285.0
const NOTICE: float = 330.0
const PUFF_RATE: float = 380.0
const HOP_SPEED: float = 1010.0
const GRAVITY: float = 2546.0
const DROP_HEIGHT: float = 660.0
## The part of the radius that kills. The tips of the spikes are forgiving.
const DEADLY_SHARE: float = 0.84

var state: State
## How often it has grown or, with [constant HOP], leapt.
var stage: int
var _time: float
var _size: float
var _fall_speed: float
var _range: Rect2


func reset() -> void:
	state = State.WAITING
	stage = 0
	_time = 0.0
	_size = SMALL
	_fall_speed = 0.0
	_range = Playfield.to_pixels(spec.cells)
	_place(_range.position.x if is_chasing() else _range.end.x - SMALL, _range.end.y - DROP_HEIGHT)


func is_chasing() -> bool:
	return spec.travel.x >= 0


func step(player: PlayerProbe, delta: float) -> void:
	match state:
		State.WAITING:
			if player.feet.x > _range.position.x + spec.reach and player.feet.x < _range.end.x:
				state = State.FALLING
				event = &"roll_in"
		State.FALLING:
			_fall(delta)
			if rect.end.y >= _range.end.y:
				state = State.ROLLING
		State.ROLLING:
			_time += delta
			_roll(player, delta)


func _roll(player: PlayerProbe, delta: float) -> void:
	if rect.end.y < _range.end.y or _fall_speed < 0.0:
		_fall(delta)
	var speed: float = CHASE_SPEEDS[stage] if is_chasing() else -FRONT_SPEED
	var target: float = CHASE_SIZES[stage] if is_chasing() else (FRONT_SIZE if stage > 0 and spec.variant != HOP else SMALL)
	if is_chasing():
		speed = clampf(speed + (player.feet.x - rect.get_center().x - LAG) * HURRY, speed, HURRY_SPEED)
		if stage < CHASE_SIZES.size() - 1 and _time >= STEP_TIME * (stage + 1):
			stage += 1
			event = &"puff_up"
	elif stage == 0 and absf(player.feet.x - rect.get_center().x) < NOTICE:
		stage = 1
		event = &"puff_up"
		if spec.variant == HOP:
			_fall_speed = -HOP_SPEED
	_size = move_toward(_size, target, PUFF_RATE * delta)
	# It grows around its middle, but stays on the ground.
	_place(rect.get_center().x + speed * delta - _size * 0.5, rect.end.y)
	if rect.end.x > _range.end.x + 1.0 or rect.position.x < _range.position.x:
		_break()


func _fall(delta: float) -> void:
	_fall_speed += GRAVITY * delta
	var bottom: float = rect.end.y + _fall_speed * delta
	if bottom >= _range.end.y:
		bottom = _range.end.y
		_fall_speed = 0.0
	_place(rect.position.x, bottom)


func copy_state(from: PieceModel) -> void:
	var other: WheelModel = from
	state = other.state
	stage = other.stage
	rect = other.rect
	_time = other._time
	_size = other._size
	_fall_speed = other._fall_speed


## The wheel is round, so its corners are free.
func overlaps(player: Rect2) -> bool:
	if state != State.FALLING and state != State.ROLLING:
		return false
	var center: Vector2 = rect.get_center()
	return center.distance_to(center.clamp(player.position, player.end)) < _size * 0.5 * DEADLY_SHARE


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func defeat() -> bool:
	_break()
	return true


func get_state_key() -> int:
	if state == State.WAITING or state == State.BROKEN:
		return state
	return (state * 10 + stage) * 100000 + int(rect.position.x / 30.0) * 10 + int(absf(_fall_speed) / 300.0)


func _place(left: float, bottom: float) -> void:
	rect = Rect2(left, bottom - _size, _size, _size)


func _break() -> void:
	state = State.BROKEN
	event = &"burst"

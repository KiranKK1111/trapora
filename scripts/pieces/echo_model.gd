@warning_ignore_start("integer_division")
class_name EchoModel
extends PieceModel
## A shadow of the player that does exactly what they did a moment ago. Whoever stands still meets it.

## How many steps it is behind.
const DELAY: int = 78
const INSET := Vector2(9.0, 8.0)

var is_awake: bool
var is_over: bool
## Steps since it woke up.
var steps: int
## Where the player was in the last steps, as a ring.
var _trail := PackedVector2Array()


func reset() -> void:
	is_awake = false
	is_over = false
	steps = 0
	_trail.resize(DELAY)
	rect = Rect2(Playfield.to_pixels(spec.cells).position, PlayerProbe.SIZE)


## The cells are the part of the way on which it follows.
func step(player: PlayerProbe, _delta: float) -> void:
	if is_over:
		return
	if not is_awake:
		if player.feet.x > _from_x and player.feet.x < _to_x:
			is_awake = true
			event = &"echo"
		return
	if player.feet.x > _to_x:
		is_over = true
		event = &"poof"
		return
	var place: int = steps % DELAY
	if steps >= DELAY:
		rect.position = _trail[place] - Vector2(PlayerProbe.SIZE.x * 0.5, PlayerProbe.SIZE.y)
	_trail[place] = player.feet
	steps += 1


func is_out() -> bool:
	return is_awake and not is_over and steps > DELAY


func copy_state(from: PieceModel) -> void:
	var other: EchoModel = from
	is_awake = other.is_awake
	is_over = other.is_over
	steps = other.steps
	rect = other.rect
	if is_awake and not is_over:
		_trail = other._trail.duplicate()


func overlaps(player: Rect2) -> bool:
	return is_out() and rect.grow_individual(-INSET.x, -INSET.y, -INSET.x, -INSET.y).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	if not is_awake or is_over:
		return int(is_over)
	if steps <= DELAY:
		return 2 + steps / 13
	return 10 + int(rect.position.x / 45.0) * 40 + int(rect.position.y / 70.0)

class_name GhostModel
extends PieceModel
## A very shy ghost. It hides its face from whoever looks at it, and comes closer as soon as they turn around.

const SIZE := Vector2(58.0, 58.0)
const SPEED: float = 235.0
const LIFT_SPEED: float = 80.0
const NOTICE: float = 620.0
const INSET: float = 11.0

var is_awake: bool
var is_shy: bool
var is_gone: bool
var _facing: float
var _range: Rect2


## The cells are its range. The phase tells where in it the ghost waits, in percent.
func reset() -> void:
	is_awake = false
	is_shy = false
	is_gone = false
	_facing = 1.0
	_range = Playfield.to_pixels(spec.cells)
	rect = Rect2(Vector2(_range.position.x + (_range.size.x - SIZE.x) * spec.phase * 0.01, _range.end.y - SIZE.y - 6.0), SIZE)


func step(player: PlayerProbe, delta: float) -> void:
	if is_gone:
		return
	if absf(player.velocity.x) > 30.0:
		_facing = signf(player.velocity.x)
	var way: Vector2 = player.feet - Vector2(0.0, 26.0) - rect.get_center()
	if not is_awake:
		if absf(way.x) < NOTICE:
			is_awake = true
			event = &"ghost"
		return
	is_shy = way.x * _facing < 0.0
	if is_shy:
		return
	rect.position.x = clampf(rect.position.x + clampf(way.x, -SPEED * delta, SPEED * delta), _range.position.x, _range.end.x - SIZE.x)
	rect.position.y = clampf(rect.position.y + clampf(way.y, -LIFT_SPEED * delta, LIFT_SPEED * delta), _range.position.y, _range.end.y - SIZE.y)


func copy_state(from: PieceModel) -> void:
	var other: GhostModel = from
	is_awake = other.is_awake
	is_shy = other.is_shy
	is_gone = other.is_gone
	_facing = other._facing
	rect = other.rect


func overlaps(player: Rect2) -> bool:
	return is_awake and not is_gone and rect.grow(-INSET).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func defeat() -> bool:
	is_gone = true
	event = &"poof"
	return true


func get_state_key() -> int:
	if is_gone:
		return -1
	return (int(rect.position.x / 26.0) * 40 + int(rect.position.y / 40.0)) * 4 + int(is_awake) * 2 + int(_facing > 0.0)

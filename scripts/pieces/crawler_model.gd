class_name CrawlerModel
extends FoeModel
## A thorny beetle that patrols its ground. Jumping on it squashes it, touching it from the side is deadly.

const SIZE := Vector2(50.0, 34.0)

var facing: float
var _range: Rect2


func reset() -> void:
	_range = Playfield.to_pixels(spec.cells)
	facing = -1.0
	is_squashed = false
	rect = Rect2(Vector2(_range.position.x + (_range.size.x - SIZE.x) * spec.phase * 0.01, _range.end.y - SIZE.y), SIZE)


func step(_player: PlayerProbe, delta: float) -> void:
	if is_squashed:
		return
	# The period is the time to cross the whole range once.
	rect.position.x += facing * (_range.size.x - SIZE.x) / (spec.period * 0.1) * delta
	if rect.position.x <= _range.position.x:
		rect.position.x = _range.position.x
		facing = 1.0
	elif rect.end.x >= _range.end.x:
		rect.position.x = _range.end.x - SIZE.x
		facing = -1.0


func copy_state(from: PieceModel) -> void:
	var other: CrawlerModel = from
	facing = other.facing
	is_squashed = other.is_squashed
	rect = other.rect


func get_state_key() -> int:
	return -1 if is_squashed else int(rect.position.x / 24.0) * 2 + int(facing > 0.0)

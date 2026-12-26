class_name FlyerModel
extends FoeModel
## A moth that flies back and forth in waves.

const SIZE := Vector2(48.0, 36.0)
const WAVE_HEIGHT: float = 46.0
const WAVES: float = 3.0

var facing: float
var _time: float


func reset() -> void:
	is_squashed = false
	_time = spec.period * 0.1 * spec.phase * 0.01
	_place()


func step(_player: PlayerProbe, delta: float) -> void:
	if not is_squashed:
		_time += delta
		_place()


func copy_state(from: PieceModel) -> void:
	var other: FlyerModel = from
	_time = other._time
	is_squashed = other.is_squashed
	_place()


func get_state_key() -> int:
	return -1 if is_squashed else int(fposmod(_time, spec.period * 0.1) * 7.0)


## One period is the way there and back.
func _place() -> void:
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	var share: float = fposmod(_time / (spec.period * 0.1), 1.0)
	facing = -1.0 if share < 0.5 else 1.0
	var way: float = 1.0 - absf(share * 2.0 - 1.0)
	rect = Rect2(Vector2(area.end.x - SIZE.x - way * (area.size.x - SIZE.x), area.get_center().y - SIZE.y * 0.5 + sin(share * TAU * WAVES) * WAVE_HEIGHT), SIZE)

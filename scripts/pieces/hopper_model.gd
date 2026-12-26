class_name HopperModel
extends FoeModel
## A seed frog that crosses its ground in high hops and rests between them.

const SIZE := Vector2(46.0, 40.0)
const HOP_HEIGHT: float = 118.0
const HOP_WIDTH: float = 90.0
## Part of a cycle spent sitting.
const REST_SHARE: float = 0.42

var facing: float
## From 0 to 1 while in the air, otherwise 0.
var hop: float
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
	var other: HopperModel = from
	_time = other._time
	is_squashed = other.is_squashed
	_place()


func get_state_key() -> int:
	return -1 if is_squashed else int(fposmod(_time, spec.period * 0.1 * _count_hops() * 2.0) * 7.0)


func _count_hops() -> int:
	return maxi(floori((spec.cells.size.x * Playfield.CELL - SIZE.x) / HOP_WIDTH), 1)


## The position follows from the time alone. One period is one rest and one hop.
func _place() -> void:
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	var hops: int = _count_hops()
	var cycle: float = _time / (spec.period * 0.1)
	var done: int = floori(cycle)
	hop = maxf((cycle - done - REST_SHARE) / (1.0 - REST_SHARE), 0.0)
	var way: int = posmod(done, hops * 2)
	facing = -1.0 if way < hops else 1.0
	var steps: float = way + hop
	if steps > hops:
		steps = hops * 2 - steps
	rect = Rect2(Vector2(area.end.x - SIZE.x - steps * HOP_WIDTH, area.end.y - SIZE.y - sin(hop * PI) * HOP_HEIGHT), SIZE)

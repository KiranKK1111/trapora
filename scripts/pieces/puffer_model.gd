class_name PufferModel
extends SwimmerModel
## A small round fish that swims to and fro, until somebody comes close. Then it is a large round fish full of spines.

const SMALL: float = 44.0
const LARGE: float = 142.0
const FEAR: float = 185.0
const CALM: float = 260.0
const GROW_TIME: float = 0.42
const SHRINK_TIME: float = 1.1

## 0 is small, 1 is as large as it gets.
var swell: float
var facing: float
var is_scared: bool
var _time: float


func reset() -> void:
	is_squashed = false
	is_scared = false
	swell = 0.0
	_time = spec.period * 0.1 * spec.phase * 0.01
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	if is_squashed:
		return
	var distance: float = rect.get_center().distance_to(player.get_rect().get_center())
	if not is_scared and distance < FEAR:
		is_scared = true
		event = &"puffer"
	elif is_scared and distance > CALM:
		is_scared = false
	if is_scared:
		swell = minf(swell + delta / GROW_TIME, 1.0)
	else:
		swell = maxf(swell - delta / SHRINK_TIME, 0.0)
		_time += delta * (1.0 - swell)
	_place()


func copy_state(from: PieceModel) -> void:
	var other: PufferModel = from
	is_squashed = other.is_squashed
	is_scared = other.is_scared
	swell = other.swell
	_time = other._time
	_place()


func get_state_key() -> int:
	return -1 if is_squashed else int(swell * 6.0) * 100 + int(fposmod(_time, spec.period * 0.1) * 4.0) + (50000 if is_scared else 0)


func _place() -> void:
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	var share: float = fposmod(_time / (spec.period * 0.1), 1.0)
	facing = 1.0 if share < 0.5 else -1.0
	var way: float = 1.0 - absf(share * 2.0 - 1.0)
	var size: float = lerpf(SMALL, LARGE, ease(swell, 0.5))
	var center := Vector2(lerpf(area.position.x + SMALL, area.end.x - SMALL, way), area.get_center().y + sin(share * TAU * 2.0) * 9.0)
	rect = Rect2(center - Vector2.ONE * size * 0.5, Vector2.ONE * size)

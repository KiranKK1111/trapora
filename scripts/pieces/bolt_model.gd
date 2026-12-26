class_name BoltModel
extends PieceModel
## A place that lightning likes. The ground glows before it strikes again.

const WARN_TIME: float = 0.75
const STRIKE_TIME: float = 0.2
const WIDTH: float = 46.0

var time: float


func reset() -> void:
	time = spec.period * 0.1 * spec.phase * 0.01
	rect = Playfield.to_pixels(spec.cells)
	rect = Rect2(rect.get_center().x - WIDTH * 0.5, rect.position.y, WIDTH, rect.size.y)


## The period is the time from one strike to the next. A cycle ends with the strike.
func step(_player: PlayerProbe, delta: float) -> void:
	var was_striking: bool = is_striking()
	time = fmod(time + delta, spec.period * 0.1)
	if is_striking() and not was_striking:
		event = &"strike"


func is_striking() -> bool:
	return time >= spec.period * 0.1 - STRIKE_TIME


## Rises from 0 to 1 before the strike.
func get_warning() -> float:
	return clampf(1.0 - (spec.period * 0.1 - STRIKE_TIME - time) / WARN_TIME, 0.0, 1.0)


func copy_state(from: PieceModel) -> void:
	time = (from as BoltModel).time


func overlaps(player: Rect2) -> bool:
	return is_striking() and rect.intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return int(time * 8.0)

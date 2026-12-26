class_name JellyModel
extends SwimmerModel
## A jellyfish that rises and sinks in slow pulses.

const SIZE := Vector2(62.0, 58.0)
const PULSES: float = 4.0
const PULSE_DEPTH: float = 0.035

var time: float


func reset() -> void:
	is_squashed = false
	time = spec.period * 0.1 * spec.phase * 0.01
	_place()


func step(_player: PlayerProbe, delta: float) -> void:
	if not is_squashed:
		time += delta
		_place()


func copy_state(from: PieceModel) -> void:
	time = (from as JellyModel).time
	is_squashed = (from as JellyModel).is_squashed
	_place()


## Position in the cycle, from 0 to 1. The first half leads up.
func get_share() -> float:
	return fposmod(time / (spec.period * 0.1), 1.0)


func get_state_key() -> int:
	return -1 if is_squashed else int(get_share() * 24.0)


func _place() -> void:
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	var share: float = get_share()
	var way: float = 0.5 - 0.5 * cos(share * TAU) + PULSE_DEPTH * sin(share * TAU * PULSES)
	rect = Rect2(Vector2(area.get_center().x - SIZE.x * 0.5, lerpf(area.end.y - SIZE.y, area.position.y, way)), SIZE)

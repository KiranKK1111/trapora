class_name PendulumModel
extends PieceModel
## A heavy log full of spikes that swings on a vine.

const AMPLITUDE: float = 1.08
const RADIUS: float = 40.0
## How far from its middle it kills: as far as its spikes are drawn, less a little that forgives a graze of the very tips.
## Must follow [constant PendulumView.HEIGHT], of which the tips reach 0.45.
const REACH: float = 44.0

var time: float


## The cell is where the vine is tied, travel.y its length in cells, and the period one swing there and back.
func _init(p_spec: PieceSpec) -> void:
	super(p_spec)
	var swing: float = sin(AMPLITUDE) * get_length() + REACH
	_from_x = get_pivot().x - swing
	_to_x = get_pivot().x + swing


func reset() -> void:
	time = spec.period * 0.1 * spec.phase * 0.01
	_place()


func step(_player: PlayerProbe, delta: float) -> void:
	var before: float = cos(get_phase())
	time += delta
	_place()
	if before * cos(get_phase()) < 0.0:
		event = &"swoosh"


func copy_state(from: PieceModel) -> void:
	time = (from as PendulumModel).time
	_place()


func get_phase() -> float:
	return time * TAU / (spec.period * 0.1)


## 0 hangs straight down, positive is to the right.
func get_angle() -> float:
	return sin(get_phase()) * AMPLITUDE


func get_pivot() -> Vector2:
	return Playfield.to_pixels(spec.cells).get_center()


func get_length() -> float:
	return spec.travel.y * Playfield.CELL


func overlaps(player: Rect2) -> bool:
	var center: Vector2 = rect.get_center()
	return center.distance_to(center.clamp(player.position, player.end)) < REACH


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return int(fposmod(time, spec.period * 0.1) * 8.0)


func _place() -> void:
	var center: Vector2 = get_pivot() + Vector2(sin(get_angle()), cos(get_angle())) * get_length()
	rect = Rect2(center - Vector2.ONE * RADIUS, Vector2.ONE * RADIUS * 2.0)

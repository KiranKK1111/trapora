class_name TimberModel
extends PieceModel
## A tree like all the others, until it creaks and falls. Afterwards it is a bridge.

enum State { STANDING, CREAKING, FALLING, LYING }

const CREAK_TIME: float = 0.6
const FALL_TIME: float = 0.72
const THICKNESS: float = 46.0

var state: State
var time: float


## The cells are the standing trunk, from its top to its foot. It falls towards travel.x.
func _init(p_spec: PieceSpec) -> void:
	super(p_spec)
	var length: float = p_spec.cells.size.y * Playfield.CELL
	var foot: Vector2 = get_foot()
	_from_x = minf(_from_x, foot.x + minf(get_way() * length, 0.0))
	_to_x = maxf(_to_x, foot.x + maxf(get_way() * length, 0.0))


func reset() -> void:
	state = State.STANDING
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.STANDING:
			if absf(player.feet.x - get_foot().x) < spec.reach:
				_enter(State.CREAKING)
				event = &"creak"
		State.CREAKING:
			if time >= CREAK_TIME:
				_enter(State.FALLING)
				event = &"timber"
		State.FALLING:
			if time >= FALL_TIME:
				_enter(State.LYING)
				event = &"slam"
				_lie_down()


func copy_state(from: PieceModel) -> void:
	var other: TimberModel = from
	state = other.state
	time = other.time
	rect = other.rect


func get_way() -> float:
	return signf(spec.travel.x)


func get_foot() -> Vector2:
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	return Vector2(area.get_center().x, area.end.y)


## How far it has fallen, from 0 for upright to 1 for flat.
func get_tilt() -> float:
	match state:
		State.FALLING:
			return minf(pow(time / FALL_TIME, 2.6), 1.0)
		State.LYING:
			return 1.0
	return 0.0


func is_solid() -> bool:
	return state == State.LYING


## The falling trunk, checked at a few points along its length.
func overlaps(player: Rect2) -> bool:
	if state != State.FALLING:
		return false
	var length: float = spec.cells.size.y * Playfield.CELL
	var along := Vector2.from_angle(-PI * 0.5 + get_way() * get_tilt() * PI * 0.5)
	var area: Rect2 = player.grow(THICKNESS * 0.32)
	for part: int in range(1, 13):
		if area.has_point(get_foot() + Vector2(0.0, -THICKNESS * 0.5) + along * length * part / 12.0):
			return true
	return false


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return state * 100 + (int(time * 10.0) if state in [State.CREAKING, State.FALLING] else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0


## The trunk sinks into the ground a little, so that its back is easy to step on.
func _lie_down() -> void:
	var foot: Vector2 = get_foot()
	var length: float = spec.cells.size.y * Playfield.CELL
	rect = Rect2(foot.x if get_way() > 0.0 else foot.x - length, foot.y - THICKNESS * 0.5, length, THICKNESS)

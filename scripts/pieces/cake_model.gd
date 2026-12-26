class_name CakeModel
extends PieceModel
## A birthday cake. The candle is a fuse, and only sometimes it is really somebody's birthday.

enum State { WAITING, BURNING, BURSTING, GONE }

const PARTY := &"party" ## Confetti, and nothing else.
const RADIUS: float = 165.0
const BURST_TIME: float = 0.22

var state: State
var time: float


## The period is the length of the fuse in tenths of a second.
func reset() -> void:
	state = State.WAITING
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.WAITING:
			if absf(player.feet.x - rect.get_center().x) < spec.reach:
				_enter(State.BURNING)
				event = &"fuse"
		State.BURNING:
			if time >= spec.period * 0.1:
				_enter(State.BURSTING)
				event = &"party" if is_party() else &"boom"
		State.BURSTING:
			if time >= BURST_TIME:
				_enter(State.GONE)


func is_party() -> bool:
	return spec.variant == PARTY


func copy_state(from: PieceModel) -> void:
	state = (from as CakeModel).state
	time = (from as CakeModel).time


func is_near(x: float, distance: float) -> bool:
	return super(x, distance + RADIUS)


func overlaps(player: Rect2) -> bool:
	if state != State.BURSTING or is_party():
		return false
	var center := Vector2(rect.get_center().x, rect.end.y - 30.0)
	return center.distance_to(center.clamp(player.position, player.end)) < RADIUS


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return state * 100 + (int(time * 8.0) if state == State.BURNING or state == State.BURSTING else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0

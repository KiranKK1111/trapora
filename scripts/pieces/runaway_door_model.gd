class_name RunawayDoorModel
extends PieceModel
## The real exit, which jumps away several times before it gives up at its final place.
## A teasing one also jumps back over the player's head.

const TEASING := &"teasing"
## The places a teasing door jumps to, as shares of the whole way.
const TEASING_PLACES: Array[float] = [0.0, 0.42, 0.2, 0.72, 0.5, 1.0]
const TEASING_PAUSE: float = 0.12
const JUMP_TIME: float = 0.5
const JUMP_HEIGHT: float = 130.0

## Finished and running jumps.
var jumps: int
## Seconds since the current jump began. Not less than the jump time while standing.
var time: float


func reset() -> void:
	jumps = 0
	time = JUMP_TIME
	_place()


## travel.x is the whole way in cells, the period is the number of jumps.
func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	var is_close: bool = rect.get_center().x - player.feet.x < spec.reach
	if time >= JUMP_TIME + (TEASING_PAUSE if is_teasing() else 0.0) and jumps < get_jump_count() and is_close:
		jumps += 1
		time = 0.0
		event = &"run_away"
	_place()


func copy_state(from: PieceModel) -> void:
	jumps = (from as RunawayDoorModel).jumps
	time = (from as RunawayDoorModel).time
	_place()


func _place() -> void:
	var share: float = minf(time / JUMP_TIME, 1.0)
	var way: float = lerpf(_get_place(maxi(jumps - 1, 0)), _get_place(jumps), share)
	rect = Playfield.to_pixels(spec.cells)
	rect.position += Vector2(spec.travel.x * Playfield.CELL * way, -sin(share * PI) * JUMP_HEIGHT * (1.6 if is_teasing() else 1.0))


func is_teasing() -> bool:
	return spec.variant == TEASING


func get_jump_count() -> int:
	return TEASING_PLACES.size() - 1 if is_teasing() else spec.period


func _get_place(index: int) -> float:
	return TEASING_PLACES[index] if is_teasing() else float(index) / spec.period

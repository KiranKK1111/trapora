class_name RunawayDoorModel
extends PieceModel
## The real exit, which jumps away several times before it gives up at its final place.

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
	if time >= JUMP_TIME and jumps < spec.period and rect.get_center().x - player.feet.x < spec.reach:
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
	var done: float = maxf(jumps - 1.0 + share, 0.0)
	rect = Playfield.to_pixels(spec.cells)
	rect.position += Vector2(spec.travel.x * Playfield.CELL * done / spec.period, -sin(share * PI) * JUMP_HEIGHT)

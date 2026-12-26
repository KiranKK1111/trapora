class_name SneakyThornsModel
extends PieceModel
## Thorns that look like all others, but move once when triggered: they chase the player or hide in fear.

const DELAY: float = 0.05
const SPEED: float = 560.0

## Seconds since they were triggered, or -1.
var time: float


func reset() -> void:
	time = -1.0
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	if time >= 0.0:
		time += delta
		_place()
	elif PieceTrigger.is_met(spec, rect, player):
		time = 0.0
		event = &"rustle"


func copy_state(from: PieceModel) -> void:
	time = (from as SneakyThornsModel).time
	_place()


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return -1 if time < 0.0 else mini(int(time * 8.0), 12)


func _place() -> void:
	rect = SpikeShape.get_deadly_area(spec.cells)
	rect.position += Vector2(spec.travel * Playfield.CELL).limit_length(SPEED * maxf(time - DELAY, 0.0))

class_name FaithModel
extends PieceModel
## A bridge that nobody can see until they stand on it.

## Seconds since somebody stood on it, or -1.
var time: float


func reset() -> void:
	time = -1.0
	rect = Playfield.to_pixels(spec.cells)
	rect.size.y = Playfield.CELL * 0.5


func step(player: PlayerProbe, delta: float) -> void:
	if time >= 0.0:
		time += delta
	elif player.is_standing_on(rect):
		time = 0.0
		event = &"twinkle"


func copy_state(from: PieceModel) -> void:
	time = (from as FaithModel).time


func is_solid() -> bool:
	return true

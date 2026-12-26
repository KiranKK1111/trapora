class_name VortexModel
extends PieceModel
## A hole between two worlds. Nobody can see it until it opens under their feet.

var is_open: bool
## Seconds since it opened. Only the view uses it.
var time: float


func reset() -> void:
	is_open = false
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	if not is_open and player.on_floor and player.feet.x > rect.position.x and player.feet.x < rect.end.x:
		is_open = true
		time = 0.0
		event = &"rift"


func copy_state(from: PieceModel) -> void:
	is_open = (from as VortexModel).is_open
	time = (from as VortexModel).time

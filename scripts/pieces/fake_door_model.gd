class_name FakeDoorModel
extends PieceModel
## Looks exactly like the exit or like a lap lantern, but laughs at whoever comes close and disappears.

const LANTERN := &"lantern"
const LAUGH_TIME: float = 0.9

## Seconds since it was found out, or -1.
var time: float


func reset() -> void:
	time = -1.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	if time >= 0.0:
		time += delta
		if time >= LAUGH_TIME and time - delta < LAUGH_TIME:
			event = &"vanish"
	elif absf(player.feet.x - rect.get_center().x) < spec.reach:
		time = 0.0
		event = &"tease"


func copy_state(from: PieceModel) -> void:
	time = (from as FakeDoorModel).time

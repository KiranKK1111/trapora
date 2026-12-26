class_name JackModel
extends PieceModel
## A piece of ground with a spring below. It throws up whoever steps on it.

const LAUNCH_SPEED: float = 1240.0

## Seconds since it last went off.
var since_launch: float


func reset() -> void:
	since_launch = 10.0
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(area.position.x + 10.0, area.position.y - 6.0, area.size.x - 20.0, 12.0)


func step(_player: PlayerProbe, delta: float) -> void:
	since_launch += delta


func copy_state(from: PieceModel) -> void:
	since_launch = (from as JackModel).since_launch


func touch(player: PlayerProbe) -> Contact:
	if not player.on_floor or spec.variant == PieceTrigger.NEVER:
		return Contact.NONE
	since_launch = 0.0
	event = &"spring"
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return LAUNCH_SPEED

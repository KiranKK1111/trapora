class_name BouncerModel
extends PieceModel
## A mushroom that throws the player high into the air.

const BOUNCE_SPEED: float = 1290.0
## How deep the feet may be in the cap to still count as landing on it.
const LANDING_DEPTH: float = 34.0

## Seconds since the last bounce. Only the view uses it.
var since_bounce: float


func reset() -> void:
	since_bounce = 10.0
	rect = Playfield.to_pixels(spec.cells)
	rect.position.y += 10.0
	rect.size.y -= 10.0


func step(_player: PlayerProbe, delta: float) -> void:
	since_bounce += delta


func copy_state(from: PieceModel) -> void:
	since_bounce = (from as BouncerModel).since_bounce


func touch(player: PlayerProbe) -> Contact:
	if player.velocity.y > 0.0 and player.feet.y < rect.position.y + LANDING_DEPTH:
		since_bounce = 0.0
		event = &"bounce"
		return Contact.BOUNCE
	return Contact.NONE


func get_bounce_speed() -> float:
	return BOUNCE_SPEED

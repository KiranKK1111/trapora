class_name PeelModel
extends PieceModel
## A banana peel. The oldest joke there is, and it still works.

const KICK: float = 800.0
const HOP: float = 620.0

## Seconds since somebody slipped, or -1.
var time: float
## Where it threw the player: -1 or 1.
var side: float


func reset() -> void:
	time = -1.0
	side = 1.0
	rect = Playfield.to_pixels(spec.cells).grow_individual(-14.0, -36.0, -14.0, 0.0)


func step(_player: PlayerProbe, delta: float) -> void:
	if time >= 0.0:
		time += delta


func copy_state(from: PieceModel) -> void:
	time = (from as PeelModel).time
	side = (from as PeelModel).side


func overlaps(player: Rect2) -> bool:
	return time < 0.0 and rect.intersects(player)


func touch(player: PlayerProbe) -> Contact:
	if not player.on_floor:
		return Contact.NONE
	time = 0.0
	side = -1.0 if player.velocity.x < 0.0 else 1.0
	event = &"slip"
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return HOP


func get_kick() -> float:
	return KICK * side


func get_state_key() -> int:
	return int(time >= 0.0)

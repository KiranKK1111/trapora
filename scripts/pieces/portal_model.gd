class_name PortalModel
extends PieceModel
## A door that really is a door. It leads somewhere else in the level, and not always forward.

const REST_TIME: float = 0.8
const REACH: float = 16.0

## Seconds until it can be used again.
var rest: float


## The travel leads from this door to the place in front of the other one, in cells.
func reset() -> void:
	rest = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	rest = maxf(rest - delta, 0.0)
	if rest == 0.0 and player.on_floor and absf(player.feet.x - rect.get_center().x) < REACH and absf(player.feet.y - rect.end.y) < 2.0:
		rest = REST_TIME
		event = &"portal"


func get_warp() -> Vector2:
	return Vector2(rect.get_center().x, rect.end.y) + Vector2(spec.travel * Playfield.CELL) if rest == REST_TIME else Vector2.INF


func copy_state(from: PieceModel) -> void:
	rest = (from as PortalModel).rest


func get_state_key() -> int:
	return ceili(rest * 5.0)

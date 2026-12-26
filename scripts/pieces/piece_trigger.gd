class_name PieceTrigger
extends RefCounted
## The moments that can set off a trick.

const NEAR := &"near" ## The player comes within reach.
const STEP := &"step" ## The player stands on it.
const AIR := &"air" ## The player is in the air within reach.
const NEVER := &"never" ## A bluff.


static func is_met(spec: PieceSpec, area: Rect2, player: PlayerProbe) -> bool:
	match spec.variant:
		NEAR:
			return _get_distance(area, player) < spec.reach
		AIR:
			return not player.on_floor and _get_distance(area, player) < spec.reach
		STEP:
			return player.is_standing_on(area)
	return false


## Horizontal distance between the player and the area, 0 when above each other.
static func _get_distance(area: Rect2, player: PlayerProbe) -> float:
	return maxf(maxf(area.position.x - player.feet.x, player.feet.x - area.end.x), 0.0)

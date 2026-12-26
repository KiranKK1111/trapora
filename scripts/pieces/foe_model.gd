@abstract
class_name FoeModel
extends PieceModel
## A creature that can be squashed from above and is deadly from any other side.

const STOMP_SPEED: float = 700.0
## Forgiving: the feet may be this far below its back and still count as a stomp.
const STOMP_DEPTH: float = 24.0
const HIT_INSET := Vector2(7.0, 6.0)

var is_squashed: bool = false


func touch(player: PlayerProbe) -> Contact:
	if is_squashed:
		return Contact.NONE
	if player.velocity.y > 0.0 and player.feet.y < rect.position.y + STOMP_DEPTH:
		defeat()
		return Contact.BOUNCE
	return Contact.KILL if is_deadly_to(player.get_rect()) else Contact.NONE


## The deadly part is smaller than the drawing, so near misses survive.
func is_deadly_to(player: Rect2) -> bool:
	return rect.grow_individual(-HIT_INSET.x, -HIT_INSET.y, -HIT_INSET.x, 0.0).intersects(player)


## Whether sparks and thunder can hit it. Something in disguise is left alone, or it would be given away.
func is_target() -> bool:
	return not is_squashed


func defeat() -> bool:
	if not is_squashed:
		is_squashed = true
		event = &"stomp"
	return true


func get_bounce_speed() -> float:
	return STOMP_SPEED

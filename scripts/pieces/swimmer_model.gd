@abstract
class_name SwimmerModel
extends FoeModel
## A creature of the sea. Nobody can stomp in water, but sparks and a shining player defeat it.


func touch(player: PlayerProbe) -> Contact:
	return Contact.KILL if not is_squashed and is_deadly_to(player.get_rect()) else Contact.NONE


## Shapes in water are round, so the corners are harmless.
func is_deadly_to(player: Rect2) -> bool:
	var center: Vector2 = rect.get_center()
	var nearest: Vector2 = center.clamp(player.position, player.end)
	var away: Vector2 = (nearest - center) / (rect.size * 0.5 - HIT_INSET * 0.5)
	return away.length_squared() < 1.0

class_name PlayerProbe
extends RefCounted
## What a piece may know about the player.

const SIZE := Vector2(36.0, 50.0)

var feet: Vector2
var velocity: Vector2
var on_floor: bool
## Whether the player is deep enough in water to swim.
var in_water: bool = false


func get_rect() -> Rect2:
	return Rect2(feet.x - SIZE.x * 0.5, feet.y - SIZE.y, SIZE.x, SIZE.y)


func is_standing_on(rect: Rect2) -> bool:
	return on_floor and absf(feet.y - rect.position.y) < 6.0 \
			and feet.x + SIZE.x * 0.5 > rect.position.x and feet.x - SIZE.x * 0.5 < rect.end.x

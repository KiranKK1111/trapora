class_name Prey
extends RefCounted
## The hero in the power of something. A catch moves it, and the figure on screen follows.

## The middle of the body, in the pixels of the level.
var at: Vector2
var turn: float = 0.0
var stretch := Vector2.ONE
var alpha: float = 1.0
## 1 fights with arms and legs, 0 hangs limp, and below 0 nothing moves at all.
var struggle: float = 1.0
## What lies on the hero, such as frost or soot. Its alpha is how much of the hero it covers.
var color := Color(1.0, 1.0, 1.0, 0.0)
## Where the hero is drawn between other things.
var layer: int = 3
var in_water: bool = false
## The height of the ground below.
var floor_y: float
## Asks the level for the ground below a place: (x, from_y) -> y, or INF over a pit. Without it the ground is flat.
var find_floor := Callable()
## What can be heard and seen since the last look.
var events: Array[StringName] = []


func _init(feet: Vector2 = Vector2.ZERO, is_wet: bool = false) -> void:
	at = feet - Vector2(0.0, PlayerProbe.SIZE.y * 0.5)
	floor_y = feet.y
	in_water = is_wet


## The height of the ground below a place, or INF where there is none.
func get_floor(x: float, from_y: float) -> float:
	return find_floor.call(x, from_y) as float if find_floor.is_valid() else floor_y

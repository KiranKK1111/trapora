class_name Route
extends RefCounted
## The result of looking for a way through a lap.

## One stretch of constant input.
class Leg:
	extends RefCounted
	var axis: float
	## Steps for which jump is held from the start of the leg. 0 means no jump.
	var hold: int
	## Steps after which the direction is released. The rest of the leg has no direction.
	var steer: int
	var steps: int

var is_found: bool = false
var legs: Array[Leg] = []
var steps: int = 0
## How far the search got, in pixels. Shows where an impossible lap breaks.
var farthest_x: float = 0.0
var expansions: int = 0


func get_seconds() -> float:
	return steps * LevelSimulation.DELTA


## The input for each step of the route, ready to be played.
func get_intents() -> Array[PlayerIntent]:
	var intents: Array[PlayerIntent] = []
	for leg: Leg in legs:
		for index: int in leg.steps:
			intents.append(create_intent(leg, index))
	return intents


static func create_intent(leg: Leg, index: int) -> PlayerIntent:
	return PlayerIntent.new(leg.axis if index < leg.steer else 0.0, index == 0 and leg.hold > 0, index < leg.hold)

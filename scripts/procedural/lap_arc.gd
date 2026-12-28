class_name LapArc
extends RefCounted
## How tense a lap is from its start to its end. Without an arc every part of a lap was as hard as every other, and a
## player never got a moment to breathe or a moment to fear.
##
## Each shape is written by hand, as a director would plan a scene: where it is calm, where it builds, where it peaks
## and how it lets go. The generator makes the passages easier or harder along the arc, deals tricks only where the
## arc is high, and leaves open ground after a peak.

enum Shape { RISING, TWIN_PEAKS, AMBUSH, STORM }

## Tricks are dealt only where the arc is at least this high.
const TRICK_FROM: float = 0.72
## After a stretch this tense, the player gets room to breathe.
const PEAK: float = 0.95
const CALM: float = 0.7
## The tension at nine places of a lap, from its lantern to the next. 1 is the difficulty of the level.
const SHAPES: Dictionary[Shape, Array] = {
	# A slow climb to the hardest moment shortly before the end.
	Shape.RISING: [0.5, 0.62, 0.74, 0.84, 0.92, 1.0, 1.12, 0.9, 0.55],
	# Two waves with a valley to rest in.
	Shape.TWIN_PEAKS: [0.55, 0.8, 1.05, 0.76, 0.5, 0.8, 1.1, 0.85, 0.55],
	# Nothing happens for a long time. Then everything does.
	Shape.AMBUSH: [0.5, 0.52, 0.56, 0.62, 1.15, 1.02, 0.62, 0.55, 0.5],
	# It begins in the middle of trouble, lets go once, and comes back.
	Shape.STORM: [0.92, 1.06, 0.9, 0.6, 0.55, 0.86, 1.1, 0.95, 0.6],
}
## The order in which the shapes take turns. Two laps in a row never have the same one.
const TURNS: Array[Shape] = [Shape.RISING, Shape.TWIN_PEAKS, Shape.AMBUSH, Shape.TWIN_PEAKS, Shape.STORM, Shape.RISING, Shape.AMBUSH, Shape.STORM]


## The very first lap of the game rises gently, and the last lap of every level climbs to its end.
static func choose(number: int, lap: int, last_lap: int) -> Shape:
	if lap == last_lap or (number == 1 and lap == 0):
		return Shape.RISING
	var shape: Shape = TURNS[(number * 3 + lap) % TURNS.size()]
	# The lap before the last must not be the same as the last.
	return Shape.TWIN_PEAKS if shape == Shape.RISING and lap == last_lap - 1 else shape


## [param progress] goes from 0 at the start of the lap to 1 at its end.
static func get_tension(shape: Shape, progress: float) -> float:
	var points: Array = SHAPES[shape]
	var place: float = clampf(progress, 0.0, 1.0) * (points.size() - 1)
	var before: int = mini(floori(place), points.size() - 2)
	return lerpf(points[before] as float, points[before + 1] as float, place - before)

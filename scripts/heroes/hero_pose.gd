class_name HeroPose
extends RefCounted
## Where every joint of a hero is at one moment, facing right, with the origin between the feet.
## Index 0 is the arm or leg farther from the viewer.

## The proportions of a grown person: legs half of the height, and a head an eighth of it.
const HIP_Y: float = -36.5
const SHOULDER_Y: float = -57.5
const HEAD_Y: float = -69.0

var hip := Vector2(0.0, HIP_Y)
var shoulder := Vector2(0.0, SHOULDER_Y)
var head := Vector2(1.0, HEAD_Y)
var head_tilt: float = 0.0
## The ankles, and how far the toes point down.
var feet: Array[Vector2] = [Vector2(-4.0, -4.0), Vector2(5.0, -4.0)]
var toes: Array[float] = [0.0, 0.0]
var hands: Array[Vector2] = [Vector2(6.0, -33.0), Vector2(-6.0, -33.0)]


func blend(from: HeroPose, to: HeroPose, weight: float) -> void:
	hip = from.hip.lerp(to.hip, weight)
	shoulder = from.shoulder.lerp(to.shoulder, weight)
	head = from.head.lerp(to.head, weight)
	head_tilt = lerpf(from.head_tilt, to.head_tilt, weight)
	for side: int in 2:
		feet[side] = from.feet[side].lerp(to.feet[side], weight)
		toes[side] = lerpf(from.toes[side], to.toes[side], weight)
		hands[side] = from.hands[side].lerp(to.hands[side], weight)

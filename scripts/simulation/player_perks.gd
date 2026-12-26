class_name PlayerPerks
extends RefCounted
## What food does for the player. It only ever helps, and no level needs it.

const BERRY := &"berry" ## Survives one hit.
const STAR := &"star" ## Invincible for a while. Creatures lose on contact.
const DANDELION := &"dandelion" ## A second jump in the air for a while.

const STAR_TIME: float = 7.0
const FLOAT_TIME: float = 14.0
## After a hit the player is safe for this long.
const RECOVERY_TIME: float = 1.4

var has_shield: bool = false
var star_time: float = 0.0
var float_time: float = 0.0
var recovery_time: float = 0.0


func reset() -> void:
	has_shield = false
	star_time = 0.0
	float_time = 0.0
	recovery_time = 0.0


func step(delta: float) -> void:
	star_time = maxf(star_time - delta, 0.0)
	float_time = maxf(float_time - delta, 0.0)
	recovery_time = maxf(recovery_time - delta, 0.0)


func apply(reward: StringName) -> void:
	match reward:
		BERRY:
			has_shield = true
		STAR:
			star_time = STAR_TIME
		DANDELION:
			float_time = FLOAT_TIME


func is_safe() -> bool:
	return star_time > 0.0 or recovery_time > 0.0


## Uses up the shield. Returns whether that saved the player.
func absorb_hit() -> bool:
	if not has_shield:
		return false
	has_shield = false
	recovery_time = RECOVERY_TIME
	return true

class_name PlayerPerks
extends RefCounted
## The power of the player. Food raises it step by step, every hit costs one step. It only helps: no level needs it.

## Each level keeps the abilities of those below.
enum Power {
	NONE,
	HEART, ## Survives a hit.
	SPARKS, ## Throws sparks at creatures ahead.
	WINGS, ## A second jump in the air.
	THUNDER, ## Hard landings defeat creatures nearby.
	LEGEND, ## Creatures lose on contact, and glimmers come flying.
	PHOENIX, ## Rises again after a fall. It has to be unlocked, see [member limit].
}

const STAR := &"star" ## Starts the star rush.
## Food that raises the power. They only taste different.
const POWER_FOODS: Array[StringName] = [&"berry", &"cupcake", &"honey"]
## A caught treasure chest does the same.
const BIG_BOUNTY := &"big_bounty"
const HIGHEST: int = Power.PHOENIX

## How long the star rush lasts.
const STAR_TIME: float = 12.0
const RUSH_SPEED: float = 1.5
## After a hit, and after a star rush, the player is safe for this long.
const RECOVERY_TIME: float = 1.6

var power: int = Power.NONE
## How far food can raise the power.
var limit: int = Power.LEGEND
var star_time: float = 0.0
var recovery_time: float = 0.0


func reset(kept_power: int = Power.NONE) -> void:
	power = kept_power
	star_time = 0.0
	recovery_time = 0.0


## The rush does not end above a pit: [param can_end] is false until the player stands on something that lasts.
func step(delta: float, can_end: bool = true) -> void:
	recovery_time = maxf(recovery_time - delta, 0.0)
	if star_time > 0.0:
		star_time = maxf(star_time - delta, 0.0 if can_end else delta)
		if star_time == 0.0:
			recovery_time = RECOVERY_TIME


func apply(reward: StringName) -> void:
	if reward == STAR:
		star_time = STAR_TIME
	elif POWER_FOODS.has(reward) or reward == BIG_BOUNTY:
		power = maxi(mini(power + 1, limit), power)


func has(ability: Power) -> bool:
	return power >= ability


func is_rushing() -> bool:
	return star_time > 0.0


func is_safe() -> bool:
	return star_time > 0.0 or recovery_time > 0.0


## Pays for a hit with one step of power. Returns whether that saved the player.
func absorb_hit() -> bool:
	if power == Power.NONE:
		return false
	power -= 1
	recovery_time = RECOVERY_TIME
	return true

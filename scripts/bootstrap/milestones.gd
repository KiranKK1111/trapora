class_name Milestones
extends RefCounted
## What waits at the great missions. It is won once and stays, even if the player starts over.

## Every so many missions there is something to win.
const EVERY: int = 25
## The mission that unlocks the sixth power.
const PHOENIX: int = 50
## The prize in points once all secrets are known.
const TREASURE: int = 25_000


static func is_milestone(mission: int) -> bool:
	return mission > 0 and mission % EVERY == 0


## The highest power of somebody who has finished [param record] missions.
static func get_power_limit(record: int) -> int:
	return PlayerPerks.Power.PHOENIX if record >= PHOENIX else PlayerPerks.Power.LEGEND


static func is_unlocked(hero: HeroDefinition, record: int) -> bool:
	return record >= hero.unlock_mission

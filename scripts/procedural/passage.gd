@abstract
class_name Passage
extends RefCounted
## A short stretch of level with one idea. It starts and ends on solid ground.

## Tricks are dealt by the [SurpriseDeck], everything else is chosen freely.
const TRICK := &"trick"

## The first level in which it may appear. Among tricks, those with a low number come earlier, see [TrickBook].
var first_level: int = 1
## How often it is chosen, compared with the others.
var weight: int = 10
## Passages of the same kind are kept apart.
var kind: StringName


func _init(p_kind: StringName, p_first_level: int, p_weight: int = 10) -> void:
	kind = p_kind
	first_level = p_first_level
	weight = p_weight


## The name of the idea. No two passages of the catalogue share one.
func get_id() -> StringName:
	return (get_script() as Script).get_global_name()


## [param difficulty] goes from 0 to 100.
@abstract func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void

@abstract
class_name LevelSource
extends RefCounted
## Supplies levels by number, starting at 1. There is no last level.


@abstract func get_level(number: int) -> LevelDefinition


## Announces that a level will be needed soon.
func prepare(_number: int) -> void:
	pass


## Whether [method get_level] would answer without a noticeable wait.
func is_ready(_number: int) -> bool:
	return true


## Call before the game ends.
func finish() -> void:
	pass

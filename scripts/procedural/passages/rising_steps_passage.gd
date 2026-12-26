class_name RisingStepsPassage
extends Passage
## Steps that grow while the player climbs them, or sink again.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < LapBuilder.HIGHEST_ROW + 4:
		to.climb(-4)
	to.ground(4)
	for index: int in random.between(2, 3):
		to.twisted_ground(2, Vector2i(0, -(index + 1)), PieceTrigger.NEAR, random.between(30, 90), PieceTrigger.NEAR, 60, Vector2i(0, 12 if index == 1 else -1))
		to.glimmer(to.column - 1, to.row - 3 - index)
	to.ground(5)

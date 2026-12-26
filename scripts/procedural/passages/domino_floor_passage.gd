class_name DominoFloorPassage
extends Passage
## The floor falls behind the player, piece by piece, and one piece ahead cannot wait.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var count: int = random.between(5, 6 + difficulty / 40)
	var hasty: int = random.between(1, count - 2)
	var other: int = 1 + (hasty + random.between(1, count - 3)) % (count - 2)
	for index: int in count:
		to.glimmer(to.column, to.row - 1)
		to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR if index == hasty else PieceTrigger.STEP, 95,
				PieceTrigger.NEAR if index == other else PieceTrigger.STEP, 95)
	to.ground(4)

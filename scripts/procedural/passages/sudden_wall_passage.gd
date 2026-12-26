class_name SuddenWallPassage
extends Passage
## The ground stands up in front of the player.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 9)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	if to.row < LapBuilder.HIGHEST_ROW + 4:
		to.climb(-4)
		to.ground(3)
	to.ground(4)
	for index: int in random.between(1, 2 + difficulty / 60):
		var is_real: bool = index == 0 or random.chance(65)
		to.twisted_ground(2, Vector2i(0, -2), PieceTrigger.NEAR if is_real else PieceTrigger.NEVER, random.between(40, 110),
				PieceTrigger.STEP, 0, Vector2i(0, -2) if random.chance(50) else Vector2i(0, 12))
		to.glimmer_line(to.column - 2, to.row - 4, 2)
		if random.chance(30 + difficulty / 3):
			# Whoever clears the wall should look before landing.
			to.ground(1)
			to.gap(2)
		to.ground(random.between(4, 5))
	to.ground(1)

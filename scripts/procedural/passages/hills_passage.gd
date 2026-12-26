class_name HillsPassage
extends Passage
## Ground that rises and falls.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"hills", 1, 8)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(3, 5):
		var rise: int = random.between(1, 2) if index % 2 == 0 or random.chance(40) else -random.between(1, 3)
		to.climb(rise)
		var width: int = random.between(3, 5)
		if random.chance(20 + difficulty / 2) and width >= 4:
			to.thorns(to.column + 2, 1)
		else:
			to.glimmer(to.column + 1, to.row - 1)
		to.ground(width)

class_name GapsPassage
extends Passage
## Jumps over open pits.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"gap", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(2, 4):
		var width: int = random.between(2, 2 + mini((difficulty + 20) / 40, 2))
		to.glimmer_arc(to.column, width, to.row - 1)
		to.gap(width)
		if random.chance(35):
			to.climb(random.between(-1, 1))
		to.ground(random.between(3, 5))

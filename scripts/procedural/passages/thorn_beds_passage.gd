class_name ThornBedsPassage
extends Passage
## Thorns to hop over, in uneven rhythm.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"thorns", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(2, 4):
		to.ground(random.between(3, 5) - (1 if difficulty > 60 else 0))
		var width: int = random.between(1, 1 + mini((difficulty + 15) / 35, 2))
		to.thorns(to.column, width)
		to.glimmer_line(to.column, to.row - 3, width)
		to.ground(width)
	to.ground(2)

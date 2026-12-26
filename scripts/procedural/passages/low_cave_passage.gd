class_name LowCavePassage
extends Passage
## A low ceiling that cuts every jump short.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"thorns", 3, 8)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	var start: int = to.column
	for index: int in random.between(2, 3 + difficulty / 50):
		to.ground(random.between(3, 4))
		to.thorns(to.column, 1)
		to.ground(1)
	to.ground(3)
	to.block(Rect2i(start, to.row - 6, to.column - start, 2))
	to.glimmer_line(start + 1, to.row - 1, 2)
	to.ground(2)

class_name AmbushPassage
extends Passage
## Harmless-looking ground that is not.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"surprise", 2, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(2, 3 + difficulty / 50):
		to.ground(random.between(4, 5))
		var width: int = random.between(1, 2)
		to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, width, 1))
		to.glimmer_line(to.column, to.row - 1, width)
		to.ground(width)
	to.ground(3)

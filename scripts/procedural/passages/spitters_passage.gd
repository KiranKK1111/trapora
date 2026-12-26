class_name SpittersPassage
extends Passage
## A plant with bad table manners.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"creature", 3, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(4)
	for index: int in random.between(1, 1 + difficulty / 45):
		var width: int = random.between(7, 9)
		to.piece(PieceTypes.SPITTER, Rect2i(to.column, to.row - 2, width, 2), Vector2i.ZERO, 26 - difficulty / 12, random.between(0, 9) * 10)
		to.glimmer_line(to.column + 1, to.row - 3, width - 3)
		to.ground(width)
		to.ground(2)
	to.ground(1)

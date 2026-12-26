class_name MothsPassage
extends Passage
## Moths that cross the pits on their own time.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"creature", 3, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	for index: int in random.between(1, 2):
		var width: int = random.between(2, 3)
		to.piece(PieceTypes.FLYER, Rect2i(to.column - 1, to.row - 3, width + 5, 1), Vector2i.ZERO, 46 - difficulty / 8, random.between(0, 9) * 10)
		to.glimmer_arc(to.column, width, to.row - 1)
		to.gap(width)
		to.ground(random.between(4, 5))
	to.ground(1)

class_name HighRoadPassage
extends Passage
## Two ways: beetles below, or a careful climb with a reward above.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"creature", 2, 9)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	var start: int = to.column
	var width: int = random.between(14, 17)
	to.ledge(start, to.row - 2, 2)
	for index: int in 3:
		to.ledge(start + 4 + index * 4, to.row - 4, 2)
		to.glimmer_line(start + 4 + index * 4, to.row - 5, 2)
	for index: int in 1 + difficulty / 60:
		to.piece(PieceTypes.CRAWLER, Rect2i(start + 4, to.row - 1, width - 5, 1), Vector2i.ZERO, 70 - difficulty / 4, 40 + index * 50)
	to.ground(width)
	to.ground(2)

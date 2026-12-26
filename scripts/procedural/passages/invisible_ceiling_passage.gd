class_name InvisibleCeilingPassage
extends Passage
## Something above the pit stops every careless jump.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 3, 9)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var width: int = 3
	for index: int in random.between(1, 1 + difficulty / 40):
		to.glimmer_arc(to.column, width, to.row - 1)
		var first: int = random.between(0, 1)
		to.round = PieceSpec.Round.FIRST
		to.piece(PieceTypes.HIDDEN_BLOCK, Rect2i(to.column + first, to.row - 3, 1, 1))
		to.round = PieceSpec.Round.AGAIN
		to.piece(PieceTypes.HIDDEN_BLOCK, Rect2i(to.column + 1 - first, to.row - 3, 1, 1))
		to.round = PieceSpec.Round.ALWAYS
		to.gap(width)
		to.ground(random.between(4, 5))
	to.ground(1)

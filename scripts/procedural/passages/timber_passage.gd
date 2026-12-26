class_name TimberPassage
extends Passage
## A pit that is far too wide, and a tree that falls across it. The second time, one falls towards the player.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-2)
	to.ground(5)
	var width: int = random.between(5, 6)
	# The bridge falls every time. What comes behind it does not.
	to.piece(PieceTypes.TIMBER, Rect2i(to.column - 1, to.row - width - 2, 1, width + 2), Vector2i(1, 0), 0, 0, &"", 130)
	to.glimmer_line(to.column + 1, to.row - 2, width - 2)
	to.gap(width)
	to.ground(8)
	to.round = PieceSpec.Round.FIRST if difficulty < 40 or random.chance(50) else PieceSpec.Round.ALWAYS
	to.piece(PieceTypes.TIMBER, Rect2i(to.column, to.row - 5, 1, 5), Vector2i(-1, 0), 0, 0, &"", 230)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.TIMBER, Rect2i(to.column - 4, to.row - 5, 1, 5), Vector2i(1, 0), 0, 0, &"", 40)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(5)

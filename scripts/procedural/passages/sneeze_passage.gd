class_name SneezePassage
extends Passage
## The pit is far too wide. The creature next to it has a cold.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"no_jumping", &"bless_you")
	to.ground(6)
	for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
		to.round = turn
		to.piece(PieceTypes.SNEEZER, Rect2i(to.column - 2, to.row - 2, 2, 2), Vector2i(4, 0), 0, 0,
				SneezerModel.HICCUP if turn == PieceSpec.Round.AGAIN else &"")
	to.round = PieceSpec.Round.ALWAYS
	to.ground(3)
	var width: int = random.between(7, 8)
	to.glimmer_arc(to.column + 1, width - 2, to.row - 3)
	to.gap(width)
	to.ground(8)

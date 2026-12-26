class_name MagicianPassage
extends Passage
## A magician who trades places with the player. Once that is the only way across, once it leads back.


func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column + 1, &"magic_show", &"magic_again")
	to.ground(9)
	# The place in front of the pit that he watches from the other side.
	var width: int = random.between(8, 10)
	var stage: int = to.column - 4
	to.glimmer_line(to.column + 2, to.row - 5, width - 4)
	to.gap(width)
	to.ground(3)
	to.piece(PieceTypes.SWAPPER, Rect2i(to.column - 1, to.row - 2, 1, 2), Vector2i(stage - to.column + 1, 0), 4)
	to.ground(6)
	# The next time a colleague wants to show his trick first. He stands behind the player.
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.SWAPPER, Rect2i(stage - 5, to.row - 2, 1, 2), Vector2i(3, 0), 2, 0, SwapperModel.ONCE)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(4)

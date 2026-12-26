class_name FakeVictoryPassage
extends Passage
## A door, a fanfare, "Level complete!" And then it was not the end at all.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 8)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.sign_twice(to.column, &"exit", &"exit_maybe")
	to.ground(5)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.PRANK, Rect2i(to.column, to.row - 6, 12, 6), Vector2i.ZERO, 0, 0, PrankModel.CARD)
	to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column + 1, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, &"", 30)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column + 1, to.row - 2, 1, 2), Vector2i(-2, 0), 0, 0, &"", random.between(70, 100))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(13)

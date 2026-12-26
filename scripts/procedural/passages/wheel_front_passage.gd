class_name WheelFrontPassage
extends Passage
## Wheels from the front. One grows at the last moment and has to be jumped, the other leaps and has to be run under.


func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.sign_twice(to.column, &"small_wheels", &"jump_again")
	to.ground(4)
	var grows_first: bool = random.chance(60)
	for index: int in 2:
		var length: int = random.between(17, 19)
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			var grows: bool = grows_first == ((index + int(turn == PieceSpec.Round.AGAIN)) % 2 == 0)
			to.piece(PieceTypes.WHEEL, Rect2i(to.column, to.row - 1, length, 1), Vector2i(-1, 0), 0, 0, &"" if grows else WheelModel.HOP, 60)
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column + 5, to.row - 1, 4)
		to.ground(length)
	to.ground(3)

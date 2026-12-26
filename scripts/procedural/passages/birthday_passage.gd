class_name BirthdayPassage
extends Passage
## Cakes with one candle each. Some of them are only cakes.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 2)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.sign_twice(to.column, &"birthday", &"not_birthday")
	to.ground(4)
	var real: int = random.between(0, 1)
	for index: int in random.between(3, 4):
		for turn: int in 2:
			to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
			to.piece(PieceTypes.CAKE, Rect2i(to.column + 2, to.row - 1, 1, 1), Vector2i.ZERO, random.between(8, 14) - difficulty / 40, 0,
					&"" if (index + turn + real) % 2 == 0 else CakeModel.PARTY, random.between(200, 330))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column, to.row - 1, 2)
		to.ground(random.between(6, 7))
	to.ground(2)

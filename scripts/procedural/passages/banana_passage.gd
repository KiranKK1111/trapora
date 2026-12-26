class_name BananaPassage
extends Passage
## Banana peels. The first time they are a lucky accident, the second time there are more of them.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.sign_twice(to.column, &"clean_floor", &"cleaner_floor")
	to.ground(3)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.PEEL, Rect2i(to.column, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PEEL, Rect2i(to.column - 1, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(2)
	to.thorns(to.column, random.between(1, 2))
	to.ground(5)
	for index: int in random.between(1, 2 + difficulty / 50):
		to.round = PieceSpec.Round.AGAIN if index % 2 == 0 else PieceSpec.Round.FIRST
		to.piece(PieceTypes.PEEL, Rect2i(to.column, to.row - 1, 1, 1))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column + 1, to.row - 2, 3)
		to.ground(random.between(5, 6))
	to.ground(3)

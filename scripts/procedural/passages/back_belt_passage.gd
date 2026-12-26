class_name BackBeltPassage
extends Passage
## A moving floor that has somewhere else to be.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 2)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.sign_twice(to.column, &"fast_lane", &"slow_lane")
	to.ground(3)
	to.thorns(to.column, 1)
	to.ground(1)
	to.belt(random.between(9, 11), -1, random.between(18, 23) + difficulty / 25)
	for turn: int in 2:
		to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
		to.piece(PieceTypes.AMBUSHER, Rect2i(to.column - 3 - turn * 3, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column - 7, to.row - 3, 4)
	to.ground(5)

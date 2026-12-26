class_name PeelSlidePassage
extends Passage
## A banana peel at the edge of a pit. For once it is exactly what is needed.


func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.sign_twice(to.column, &"dont_slip", &"do_slip")
	to.ground(6)
	to.piece(PieceTypes.PEEL, Rect2i(to.column - 1, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PEEL, Rect2i(to.column + 6, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_arc(to.column, 4, to.row - 1)
	to.gap(random.between(4, 5))
	to.ground(9)
	to.thorns(to.column, 1)
	to.ground(4)

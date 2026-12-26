class_name LeapOfFaithPassage
extends Passage
## There is a bridge across the pit. It is only shy.


func _init() -> void:
	super(TRICK, 4)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-2)
	to.sign_twice(to.column, &"just_walk", &"mind_the_step")
	to.ground(5)
	var width: int = random.between(8, 11)
	var hole: int = random.between(2, width - 4)
	to.glimmer_line(to.column, to.row - 1, width)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.FAITH, Rect2i(to.column, to.row, width, 1))
	# The next time a part of it is missing.
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.FAITH, Rect2i(to.column, to.row, hole, 1))
	to.piece(PieceTypes.FAITH, Rect2i(to.column + hole + 2, to.row, width - hole - 2, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.gap(width)
	to.ground(5)

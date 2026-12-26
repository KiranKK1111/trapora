class_name SpringFloorPassage
extends Passage
## A pit too wide to jump, and ground that has other plans.


func _init() -> void:
	super(&"trick", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < LapBuilder.HIGHEST_ROW + 2:
		to.climb(-3)
		to.ground(3)
	to.ground(4)
	to.piece(PieceTypes.JACK, Rect2i(to.column, to.row, 1, 1))
	# Whoever steps carefully around the spring finds another one.
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.JACK, Rect2i(to.column - 2, to.row, 1, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(1)
	if random.chance(55):
		to.glimmer_arc(to.column, 5, to.row - 3)
		to.gap(5)
	else:
		to.thorns(to.column + 1, 3)
		to.glimmer_arc(to.column, 5, to.row - 3)
		to.ground(5)
	to.ground(4)

class_name MushroomCliffPassage
extends Passage
## A cliff only a bounce can climb.


func _init() -> void:
	super(&"bounce", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < Playfield.FLOOR_ROW - 1:
		to.climb(-6)
		to.ground(3)
	to.ground(3)
	to.piece(PieceTypes.BOUNCER, Rect2i(to.column, to.row - 1, 2, 1))
	to.glimmer_line(to.column, to.row - 5, 2)
	to.ground(3)
	to.climb(4)
	to.glimmer_line(to.column + 1, to.row - 1, 4)
	to.ground(random.between(5, 7))
	to.climb(-random.between(2, 4))
	to.ground(3)

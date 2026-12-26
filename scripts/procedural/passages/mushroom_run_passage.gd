class_name MushroomRunPassage
extends Passage
## Bouncing from mushroom to mushroom over a pit.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"bounce", 4, 8)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	to.piece(PieceTypes.BOUNCER, Rect2i(to.column, to.row - 1, 2, 1))
	to.ground(2)
	for index: int in random.between(1, 2 + difficulty / 50):
		to.glimmer_arc(to.column, 4, to.row - 4)
		to.gap(4)
		to.ledge(to.column, to.row, 2)
		to.piece(PieceTypes.BOUNCER, Rect2i(to.column, to.row - 1, 2, 1))
		to.gap(2)
	to.gap(3)
	to.ground(4)

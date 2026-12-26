class_name PodAlleyPassage
extends Passage
## Spiky pods that let go when someone walks below.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"surprise", 3, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var hang_row: int = maxi(to.row - 9, 2)
	for index: int in random.between(3, 4 + difficulty / 35):
		to.piece(PieceTypes.DROPPER, Rect2i(to.column, hang_row, 1, 1), Vector2i(random.between(2, 7), to.row - hang_row - 1))
		to.glimmer(to.column, to.row - 1)
		to.ground(random.between(3, 4))
	to.ground(2)

class_name FerryPassage
extends Passage
## A pit too wide to jump, crossed on a gliding platform.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"platform", 2, 9)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(1, 2):
		var reach: int = random.between(5, 8)
		var pace: int = random.between(140, 170) + difficulty / 2
		# Time for the way there and back, in tenths of a second.
		var period: int = reach * Playfield.CELL * 20 / pace
		to.piece(PieceTypes.MOVER, Rect2i(to.column + 1, to.row, 3, 1), Vector2i(reach, 0), period, random.between(0, 9) * 10)
		to.glimmer_line(to.column + 4, to.row - 3, reach - 2)
		to.gap(reach + 5)
		to.ground(4)

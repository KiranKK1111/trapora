class_name SwingingLogsPassage
extends Passage
## Heavy logs that swing across the way, some of them above a pit.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-1)
	to.ground(3)
	for index: int in random.between(2, 3):
		var period: int = random.between(27, 34) - difficulty / 16
		# Five cells of vine from seven cells up: the log never sweeps the ground, and is out of the way for most of its swing.
		to.piece(PieceTypes.PENDULUM, Rect2i(to.column + 3, to.row - 7, 1, 1), Vector2i(0, 5), period, random.between(0, 99))
		if random.chance(30 + difficulty / 2):
			to.ground(3)
			to.glimmer_arc(to.column, 2, to.row - 1)
			to.gap(2)
			to.ground(4)
		else:
			to.glimmer_line(to.column + 2, to.row - 1, 3)
			to.ground(8)

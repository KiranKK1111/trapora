class_name LiftPassage
extends Passage
## A platform that carries the player up a cliff.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"platform", 3, 7)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	var rise: int = to.climb(4)
	if rise < 4:
		to.climb(-rise)
		to.climb(-6)
		rise = to.climb(4)
		to.climb(-rise)
		to.ground(3)
		to.climb(4)
	to.piece(PieceTypes.MOVER, Rect2i(to.column, to.row + rise, 3, 1), Vector2i(0, -rise), random.between(38, 50) - difficulty / 10, 0)
	to.glimmer_line(to.column, to.row - 2, 3)
	to.gap(3)
	to.ground(random.between(4, 6))
	to.climb(-random.between(2, 4))
	to.ground(3)

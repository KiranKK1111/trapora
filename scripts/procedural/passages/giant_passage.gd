class_name GiantPassage
extends Passage
## The pit is much too wide. But the last piece of ground in front of it is the back of a giant, and now it is awake.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 11)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < LapBuilder.HIGHEST_ROW + 2:
		to.climb(-2)
		to.ground(3)
	to.sign_twice(to.column, &"ssh", &"lazy")
	to.ground(3)
	var way: int = random.between(8, 11)
	var giant := Rect2i(to.column, to.row, 4, 3)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.SLEEPER, giant, Vector2i(way, 0))
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.SLEEPER, giant, Vector2i(way - 2, 0), 0, 0, SleeperModel.LAZY)
	to.round = PieceSpec.Round.ALWAYS
	to.gap(4)
	to.glimmer_line(to.column + 1, to.row - 3, way - 2)
	to.gap(way + 1)
	to.ground(5)

class_name KindPitPassage
extends Passage
## The pit closes itself in time. The second time it does not.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(4)
	var width: int = random.between(3, 4)
	to.glimmer_line(to.column, to.row - 1, width)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.SHIFTER, Rect2i(to.column, to.row + 4, width, Playfield.ROWS - to.row), Vector2i(0, -4), 0, 0, PieceTrigger.NEAR, 170)
	to.round = PieceSpec.Round.ALWAYS
	to.gap(width)
	to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEVER, 0)
	to.ground(4)

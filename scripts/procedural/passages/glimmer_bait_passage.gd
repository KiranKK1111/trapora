class_name GlimmerBaitPassage
extends Passage
## Glimmers show the way. Not always the right one.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(3)
	to.glimmer_line(to.column - 2, to.row - 1, 2)
	to.glimmer_line(to.column, to.row - 1, 3)
	to.twisted_ground(3, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEVER, 0)
	to.ground(3)
	to.glimmer_line(to.column, to.row - 1, 2)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.CRUSHER, Rect2i(to.column, maxi(to.row - 6, 2), 2, 2), Vector2i(0, to.row - 2 - maxi(to.row - 6, 2)), 0, 0, PieceTrigger.NEAR, random.between(5, 30))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(5)

class_name GloveDoorPassage
extends Passage
## An exit that answers with a boxing glove. Later the glove waits until the player has walked past.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.sign_twice(to.column + 1, &"free_hugs", &"told_you")
	var has_pit: bool = random.chance(20 + difficulty / 2)
	to.ground(4)
	if has_pit:
		to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.STEP, 0)
	to.ground(5)
	var door := Rect2i(to.column, to.row - 2, 1, 2)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.PUNCHER, door, Vector2i(-2, 0), 0, 0, &"", random.between(85, 115))
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PUNCHER, door, Vector2i(3, 0), 0, 0, PuncherModel.LATE, random.between(50, 80))
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column + 2, to.row - 1, 3)
	to.ground(9)

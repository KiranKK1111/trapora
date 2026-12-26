class_name LaunchPadPassage
extends Passage
## A spring plate that throws the player across an enormous pit. The second time it takes a moment to think.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column + 1, &"long_jump", &"patience")
	to.ground(5)
	for leap: int in random.between(1, 1 + mini(difficulty / 35, 1)):
		var pad := Rect2i(to.column, to.row - 1, 2, 1)
		to.round = PieceSpec.Round.FIRST
		to.piece(PieceTypes.LAUNCHER, pad)
		to.round = PieceSpec.Round.AGAIN
		to.piece(PieceTypes.LAUNCHER, pad, Vector2i.ZERO, 0, 0, LauncherModel.LATE)
		to.round = PieceSpec.Round.ALWAYS
		to.ground(3)
		var width: int = random.between(8, 9)
		to.glimmer_arc(to.column + 1, width - 1, to.row - 6)
		to.gap(width)
		to.ground(9)

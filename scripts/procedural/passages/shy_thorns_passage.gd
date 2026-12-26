class_name ShyThornsPassage
extends Passage
## Thorns that are more afraid of the player than the other way round. Mostly.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(4)
	for index: int in random.between(2, 3 + difficulty / 60):
		var width: int = random.between(1, 2)
		var cells := Rect2i(to.column, to.row - 1, width, 1)
		var roll: int = random.between(0, 99)
		if roll < 45:
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(0, 2), 0, 0, PieceTrigger.NEAR, random.between(70, 130))
		elif roll < 70:
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(random.between(2, 3), 0), 0, 0, PieceTrigger.NEAR, random.between(80, 140))
		else:
			to.round = PieceSpec.Round.FIRST
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i.ZERO, 0, 0, PieceTrigger.NEVER)
			to.round = PieceSpec.Round.AGAIN
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(-1, 0), 0, 0, PieceTrigger.NEAR, 150)
			to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column, to.row - 3, width)
		to.ground(width + random.between(5, 6))
	to.ground(2)

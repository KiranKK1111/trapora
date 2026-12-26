class_name HoppingThornsPassage
extends Passage
## Thorns that jump to where the player is about to land.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(5)
	for index: int in random.between(1, 2 + difficulty / 60):
		var cells := Rect2i(to.column, to.row - 1, 1, 1)
		var way: int = random.between(2, 3)
		to.round = PieceSpec.Round.FIRST
		to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(way, 0), 0, 0, PieceTrigger.AIR, 130)
		to.round = PieceSpec.Round.AGAIN
		to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(-way, 0), 0, 0, PieceTrigger.NEAR if random.chance(50) else PieceTrigger.AIR, 170)
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer(to.column, to.row - 4)
		to.ground(random.between(8, 9))
	to.ground(1)

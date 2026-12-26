class_name ChasingThornsPassage
extends Passage
## Thorns that move to where the player wants to land.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(5)
	for index: int in random.between(1, 2 + difficulty / 60):
		var cells := Rect2i(to.column, to.row - 1, 1, 1)
		if random.chance(55):
			# Jumping sets them off.
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(random.between(2, 3), 0), 0, 0, PieceTrigger.AIR, random.between(60, 150))
		else:
			to.piece(PieceTypes.SNEAKY_THORNS, cells, Vector2i(-random.between(2, 4), 0), 0, 0, PieceTrigger.NEAR, random.between(170, 260))
		to.glimmer(to.column, to.row - 4)
		to.ground(random.between(8, 9))
	to.ground(1)

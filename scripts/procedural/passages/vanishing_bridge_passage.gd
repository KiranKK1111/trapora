class_name VanishingBridgePassage
extends Passage
## A bridge that disappears piece by piece.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	var count: int = random.between(4, 5 + difficulty / 50)
	var weak: int = random.between(1, count - 2)
	for index: int in count:
		var trigger: StringName = PieceTrigger.NEAR if index == weak else PieceTrigger.STEP
		to.piece(PieceTypes.SHIFTER, Rect2i(to.column, to.row, 2, 1), Vector2i(0, 14), 0, 0, trigger, random.between(20, 100))
		to.glimmer(to.column, to.row - 2)
		to.gap(2)
	to.ground(4)

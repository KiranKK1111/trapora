class_name FalseLanternPassage
extends Passage
## A lantern that saves nothing. It laughs, and the ground gives way.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 3, 8)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(5)
	to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, FakeDoorModel.LANTERN, random.between(70, 110))
	to.ground(2)
	to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR, 15, PieceTrigger.NEVER, 0)
	to.ground(1)
	to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.NEAR, 40)
	to.ground(4)

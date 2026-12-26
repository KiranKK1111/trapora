class_name FakeExitPassage
extends Passage
## The exit, already? Of course not.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 8)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(4)
	to.glimmer_line(to.column - 3, to.row - 1, 3)
	to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column + 1, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, &"", random.between(95, 150))
	to.ground(3)
	if random.chance(40 + difficulty / 2):
		# The door was only the first half of the joke.
		to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR, 20, PieceTrigger.NEVER, 0)
	to.ground(3)

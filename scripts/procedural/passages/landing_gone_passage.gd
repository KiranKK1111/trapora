class_name LandingGonePassage
extends Passage
## The place to land disappears during the jump, or the place before it does.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(3)
	to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.NEAR, 30)
	to.glimmer_arc(to.column, 2, to.row - 1)
	to.gap(2)
	to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.AIR, random.between(100, 170), PieceTrigger.NEVER, 0)
	to.ground(5)

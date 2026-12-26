class_name TrustIssuesPassage
extends Passage
## Ordinary ground, some of which drops away. Some of it only looks suspicious.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	for index: int in random.between(2, 3 + difficulty / 50):
		var roll: int = random.between(0, 99)
		var width: int = random.between(2, 3)
		to.glimmer_line(to.column, to.row - 1, width)
		if roll < 40:
			to.trick_ground(width, Vector2i(0, 12), PieceTrigger.NEAR, random.between(10, 90))
		elif roll < 70:
			to.trick_ground(width, Vector2i(0, 12), PieceTrigger.STEP)
		else:
			to.trick_ground(width, Vector2i(0, 12), PieceTrigger.NEVER)
		to.ground(random.between(2, 4))
	to.ground(2)

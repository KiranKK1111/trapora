class_name CrusherHallPassage
extends Passage
## Sleeping stone faces. Not all of them are asleep.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	var restless: int = random.between(0, 2)
	for index: int in random.between(3, 3 + difficulty / 50):
		var trigger: StringName = PieceTrigger.NEAR if index == restless or random.chance(45) else PieceTrigger.NEVER
		to.piece(PieceTypes.CRUSHER, Rect2i(to.column, to.row - 6, 2, 2), Vector2i(0, 4), 0, 0, trigger, random.between(5, 60))
		to.glimmer_line(to.column, to.row - 1, 2)
		to.ground(random.between(5, 6))
	to.ground(1)

class_name DizzyMistPassage
extends Passage
## Mist in which left is right. There is a small pit inside, of course.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 4, 8)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var length: int = random.between(8, 10)
	to.piece(PieceTypes.DRAFT, Rect2i(to.column, to.row - 6, length, 6), Vector2i.ZERO, 0, 0, DraftModel.MIRROR)
	to.glimmer_line(to.column + 1, to.row - 1, 3)
	to.ground(5)
	if random.chance(50 + difficulty / 3):
		to.gap(2)
		to.ground(length - 7)
	else:
		to.thorns(to.column, 1)
		to.ground(length - 5)
	to.ground(4)

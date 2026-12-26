class_name UpdraftPassage
extends Passage
## Warm air carries the player across a wide pit, high up where the glimmers are.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"flight", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(3)
	var width: int = random.between(5, 7)
	to.piece(PieceTypes.DRAFT, Rect2i(to.column, 3, width, to.row - 2), Vector2i(0, -1), 19, 0, DraftModel.WIND)
	for index: int in width:
		to.glimmer(to.column + index, to.row - 5 - mini(index, width - 1 - index))
	to.gap(width)
	to.ground(5)

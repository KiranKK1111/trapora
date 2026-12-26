class_name CrumblingBridgePassage
extends Passage
## Steps that give way. Standing still is not an option.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"platform", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.gap(1)
	var height: int = to.row
	for index: int in random.between(3, 4 + difficulty / 30):
		to.piece(PieceTypes.CRUMBLER, Rect2i(to.column, height, 2, 1))
		to.glimmer(to.column, height - 2)
		to.gap(2 + random.between(1, 1 + mini(difficulty / 40 + 1, 2)))
		height = clampi(height + random.between(-1, 1), LapBuilder.HIGHEST_ROW, Playfield.FLOOR_ROW)
	to.climb(to.row - height)
	to.ground(3)

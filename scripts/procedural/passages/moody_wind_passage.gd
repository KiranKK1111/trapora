class_name MoodyWindPassage
extends Passage
## Wind takes hold of whoever jumps. It carries far, and the next time it blows the other way.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 3, 10)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(3)
	var width: int = random.between(2, 3)
	var area := Rect2i(to.column - 1, to.row - 6, width + 5, 6)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.DRAFT, area, Vector2i(1, 0), random.between(8, 11), 0, DraftModel.WIND)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.DRAFT, area, Vector2i(-1, 0), random.between(5, 7), 0, DraftModel.WIND)
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_arc(to.column, width, to.row - 1)
	to.gap(width)
	to.ground(5)
	to.thorns(to.column, 1)
	to.ground(5)

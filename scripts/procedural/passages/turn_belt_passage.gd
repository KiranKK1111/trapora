class_name TurnBeltPassage
extends Passage
## A moving floor that is very helpful, up to the middle.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	to.gap(2)
	to.ground(1)
	var width: int = random.between(10, 12)
	to.round = PieceSpec.Round.FIRST
	to.belt(width, 1, random.between(20, 26), BeltModel.TURNS)
	to.column -= width
	to.round = PieceSpec.Round.AGAIN
	to.belt_only(width, -1, random.between(20, 24), BeltModel.TURNS)
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column - width + 2, to.row - 1, width - 4)
	if random.chance(40 + difficulty / 2):
		to.gap(2)
	to.ground(5)

class_name StormCloudPassage
extends Passage
## A small cloud that takes everything personally.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"sunny", &"mostly_sunny")
	to.ground(3)
	var is_kind_first: bool = random.chance(30)
	var length: int = random.between(17, 21)
	for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
		var is_kind: bool = is_kind_first == (turn == PieceSpec.Round.FIRST) and (is_kind_first or random.chance(35))
		to.round = turn
		to.piece(PieceTypes.CLOUD, Rect2i(to.column, to.row - 8, length, 8), Vector2i.ZERO, random.between(8, 14) - difficulty / 30, 0,
				CloudModel.KIND if is_kind else &"")
	to.round = PieceSpec.Round.ALWAYS
	var end: int = to.column + length
	to.ground(4)
	while to.column < end - 5:
		match random.between(0, 2):
			0:
				to.thorns(to.column, 1)
				to.ground(1)
			1:
				to.gap(2)
			2:
				to.glimmer_line(to.column, to.row - 1, 3)
				to.ground(3)
		to.ground(random.between(3, 4))
	to.ground(maxi(end - to.column, 0) + 2)

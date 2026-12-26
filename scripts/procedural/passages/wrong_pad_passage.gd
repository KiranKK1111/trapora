class_name WrongPadPassage
extends Passage
## Two spring plates. One throws the player back, the other one up to a hidden road.


func _init() -> void:
	super(&"trick", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(7)
	to.sign_twice(to.column - 2, &"other_plate", &"other_other_plate")
	for index: int in 2:
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			var is_kind: bool = (index == 1) == (turn == PieceSpec.Round.FIRST)
			to.piece(PieceTypes.LAUNCHER, Rect2i(to.column, to.row - 1, 2, 1), Vector2i.ZERO, 0, 0, LauncherModel.HIGH if is_kind else LauncherModel.BACK)
		to.round = PieceSpec.Round.ALWAYS
		to.ground(5)
	# High up lies the reward. Whoever misses it walks on below.
	var width: int = random.between(6, 8)
	to.ledge(to.column - 2, to.row - 6, width)
	to.glimmer_line(to.column - 1, to.row - 7, width - 2)
	to.piece(PieceTypes.BOUNTY, Rect2i(to.column + width - 5, to.row - 7, 2, 1))
	to.thorns(to.column + 1, 1)
	to.ground(width + 2)

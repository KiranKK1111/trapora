class_name FallingSkyPassage
extends Passage
## Everything that hangs up there comes down, one after the other.


func _init() -> void:
	super(TRICK, 2)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(3)
	var count: int = random.between(6, 8)
	var early: int = random.between(1, count - 2)
	for index: int in count:
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			# One does not wait until the player is below.
			var is_early: bool = index == early if turn == PieceSpec.Round.FIRST else index == (early + 2) % count
			to.piece(PieceTypes.DROPPER, Rect2i(to.column, to.row - 8, 1, 1), Vector2i(3 if is_early else 1, 7))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer(to.column, to.row - 1)
		to.ground(2)
	to.ground(3)

class_name BalloonRidePassage
extends Passage
## A wide pit and a few balloons. They rise, and they burst.


func _init() -> void:
	super(TRICK, 2)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-2)
	to.sign_twice(to.column, &"balloons", &"no_needles")
	to.ground(4)
	var count: int = random.between(2, 3)
	for index: int in count:
		to.gap(2)
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			# One of them is in a hurry, and next time it is another one.
			var is_hasty: bool = index == (0 if turn == PieceSpec.Round.FIRST else 1)
			to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row, 2, 1), Vector2i(0, -2 if is_hasty else -4))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer(to.column, to.row - 3)
		to.gap(2)
	to.gap(2)
	to.ground(5)

class_name HonestDoorPassage
extends Passage
## The pit is much too wide. The door in front of it is not a trick, which nobody believes any more.


func _init() -> void:
	super(TRICK, 2)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column + 1, &"real_door", &"trust_me")
	to.ground(9)
	var width: int = random.between(8, 10)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.PORTAL, Rect2i(to.column - 2, to.row - 2, 1, 2), Vector2i(width + 3, 0))
	# The next time the honest one is the other one.
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column - 2, to.row - 2, 1, 2), Vector2i(-2, 0), 0, 0, &"", 70)
	to.piece(PieceTypes.PORTAL, Rect2i(to.column - 6, to.row - 2, 1, 2), Vector2i(width + 7, 0))
	to.round = PieceSpec.Round.ALWAYS
	to.gap(width)
	to.ground(6)

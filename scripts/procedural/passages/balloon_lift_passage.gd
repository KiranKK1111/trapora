class_name BalloonLiftPassage
extends Passage
## A wall nobody can climb, and a balloon that is glad to help. Usually.


func _init() -> void:
	super(TRICK, 5)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row - 1, 2, 1), Vector2i(0, -2))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(3)
	to.piece(PieceTypes.BUOY, Rect2i(to.column, to.row - 1, 2, 1), Vector2i(0, -6))
	to.glimmer_line(to.column, to.row - 6, 2)
	to.ground(3)
	to.wall(random.between(4, 6), 6)
	to.ground(4)

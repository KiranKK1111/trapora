class_name WheelAndDoorPassage
extends Passage
## A wheel behind, a wall ahead, and a door that hopefully opens.


func _init() -> void:
	super(TRICK, 5)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"dead_end", &"other_dead_end")
	to.ground(3)
	var length: int = random.between(22, 25)
	to.piece(PieceTypes.WHEEL, Rect2i(to.column, to.row - 1, length, 1), Vector2i(1, 0), 0, 0, &"", 260)
	var end: int = to.column + length
	to.ground(9)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(end - to.column)
	for turn: int in 2:
		to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
		to.piece(PieceTypes.PORTAL, Rect2i(end - 2 - turn * 3, to.row - 2, 1, 2), Vector2i(6 + turn * 3, 0))
	to.round = PieceSpec.Round.ALWAYS
	to.wall(2, 6)
	to.ground(6)

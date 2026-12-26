class_name CrossfirePassage
extends Passage
## One boulder from behind and one from the front.


func _init() -> void:
	super(TRICK, 5)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"both_ways", &"look_left")
	to.ground(3)
	var length: int = random.between(20, 23)
	var path := Rect2i(to.column, to.row - 1, length, 1)
	to.piece(PieceTypes.ROLLER, path, Vector2i(1, 0), 0, 0, &"", 280)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 330)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 120)
	to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 620)
	to.round = PieceSpec.Round.ALWAYS
	to.glimmer_line(to.column + 6, to.row - 3, 8)
	to.ground(length + 3)

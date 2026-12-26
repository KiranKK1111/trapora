class_name GlovePongPassage
extends Passage
## One glove throws the player across the pit. The other one has an opinion about that.


func _init() -> void:
	super(TRICK, 4)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column + 1, &"express", &"return_ticket")
	to.ground(6)
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column, to.row - 2, 1, 2), Vector2i(3, 0), 0, 0, PuncherModel.LATE, 45)
	to.ground(5)
	var width: int = random.between(4, 5)
	to.glimmer_arc(to.column, width, to.row - 2)
	to.gap(width)
	to.ground(6)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.PUNCHER, Rect2i(to.column, to.row - 2, 1, 2), Vector2i(-2, 0), 0, 0, &"", 90)
	to.round = PieceSpec.Round.ALWAYS
	to.ground(6)

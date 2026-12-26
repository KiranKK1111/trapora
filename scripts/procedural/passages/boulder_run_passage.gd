class_name BoulderRunPassage
extends Passage
## A boulder drops behind the player and gives chase. Whoever expects it meets one from the front.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var length: int = random.between(17, 22)
	var path := Rect2i(to.column, to.row - 1, length, 1)
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.ROLLER, path, Vector2i(1, 0), 0, 0, &"", 280)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.ROLLER, path, Vector2i(-1, 0), 0, 0, &"", 60)
	to.round = PieceSpec.Round.ALWAYS
	var end: int = to.column + length
	to.ground(7)
	while to.column < end - 4:
		if random.chance(55 + difficulty / 4):
			to.thorns(to.column, 1)
			to.glimmer(to.column, to.row - 4)
		else:
			to.glimmer_line(to.column, to.row - 1, 2)
		to.ground(random.between(5, 6))
	to.ground(maxi(end - to.column, 0) + 3)

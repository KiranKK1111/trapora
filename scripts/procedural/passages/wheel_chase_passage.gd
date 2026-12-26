class_name WheelChasePassage
extends Passage
## A cute little wheel drops behind the player. Then it grows, and grows, and grows.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.sign_twice(to.column, &"cute_wheel", &"run")
	to.ground(3)
	var length: int = random.between(24, 28)
	to.piece(PieceTypes.WHEEL, Rect2i(to.column, to.row - 1, length, 1), Vector2i(1, 0), 0, 0, &"", 260)
	var end: int = to.column + length
	to.ground(8)
	var hurdle: int = 0
	while to.column < end - 5:
		if random.chance(50 + difficulty / 4):
			# The second time the thorns are somewhere else.
			to.round = PieceSpec.Round.FIRST if hurdle % 2 == 0 else PieceSpec.Round.AGAIN
			to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
			to.round = PieceSpec.Round.ALWAYS
			hurdle += 1
		to.glimmer(to.column, to.row - 3)
		to.ground(random.between(5, 6))
	to.ground(maxi(end - to.column, 0) + 3)

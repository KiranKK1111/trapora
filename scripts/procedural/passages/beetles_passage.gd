class_name BeetlesPassage
extends Passage
## Thorn beetles on patrol. Jump on them or over them.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"creature", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(1, 1 + (difficulty + 20) / 40):
		var width: int = random.between(6, 9)
		var pace: int = random.between(80, 110) + difficulty * 7 / 10
		to.piece(PieceTypes.CRAWLER, Rect2i(to.column + 1, to.row - 1, width - 1, 1), Vector2i.ZERO, (width - 1) * Playfield.CELL * 10 / pace, random.between(5, 10) * 10)
		to.glimmer_line(to.column + 2, to.row - 3, width - 4)
		to.ground(width)
		if random.chance(50):
			to.climb(random.between(-1, 1))
	to.ground(2)

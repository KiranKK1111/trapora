class_name HoppersPassage
extends Passage
## Seed frogs with places to be.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"creature", 2, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	for index: int in random.between(1, 1 + (difficulty + 25) / 50):
		var width: int = random.between(6, 8)
		to.piece(PieceTypes.HOPPER, Rect2i(to.column + 1, to.row - 1, width - 1, 1), Vector2i.ZERO, 13 - difficulty / 25, random.between(0, 9) * 10)
		to.glimmer_line(to.column + 2, to.row - 1, width - 3)
		to.ground(width)
	to.ground(2)

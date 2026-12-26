class_name MimicMealPassage
extends Passage
## A table full of food. Some of it is hungry too.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(3)
	var hungry: int = random.between(0, 2)
	var start: int = to.column
	for index: int in 3:
		var spot := Rect2i(start + index * 4, to.row - 1, 1, 1)
		if index == hungry or random.chance(difficulty / 3):
			to.piece(PieceTypes.MIMIC, spot.grow_individual(3, 0, 3, 0), Vector2i.ZERO, 0, 0, &"fruit", random.between(90, 150))
		else:
			to.piece(PieceTypes.FOOD, spot, Vector2i.ZERO, 0, 0, &"fruit")
	to.ground(12)
	to.ground(2)

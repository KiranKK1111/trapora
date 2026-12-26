class_name PicnicPassage
extends Passage
## A quiet place with something to eat.


func _init() -> void:
	super(&"treat", 1, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	var foods: Array[StringName] = [&"berry", &"berry", &"dandelion", &"star", &"fruit", &"fruit"]
	to.ledge(to.column + 2, to.row - 2, 3)
	to.piece(PieceTypes.FOOD, Rect2i(to.column + 3, to.row - 3, 1, 1), Vector2i.ZERO, 0, 0, foods[random.between(0, foods.size() - 1)])
	to.glimmer(to.column + 2, to.row - 3)
	to.glimmer(to.column + 4, to.row - 3)
	if random.chance(50):
		to.piece(PieceTypes.FOOD, Rect2i(to.column + 6, to.row - 1, 1, 1), Vector2i.ZERO, 0, 0, &"fruit")
	to.ground(8)

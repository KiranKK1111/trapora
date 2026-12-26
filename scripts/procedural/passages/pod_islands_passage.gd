class_name PodIslandsPassage
extends Passage
## Islands with something hanging above them.


func _init() -> void:
	super(&"surprise", 5, 8)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.gap(2)
	for index: int in random.between(3, 4):
		to.ledge(to.column, to.row, 4)
		if index > 0:
			to.piece(PieceTypes.DROPPER, Rect2i(to.column + random.between(1, 2), maxi(to.row - 9, 2), 1, 1), Vector2i(random.between(3, 5), to.row - maxi(to.row - 9, 2) - 1))
		to.glimmer(to.column + 1, to.row - 1)
		to.gap(4 + random.between(2, 3))
	to.ground(3)

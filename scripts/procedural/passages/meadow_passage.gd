class_name RestPassage
extends Passage
## A calm stretch with something to collect.


func _init() -> void:
	super(&"rest", 1, 7)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	var width: int = random.between(6, 9)
	if random.chance(60):
		to.ledge(to.column + 2, to.row - 2, random.between(2, 3))
		to.glimmer_line(to.column + 2, to.row - 3, 3)
	to.glimmer_line(to.column + 1, to.row - 1, width - 2)
	to.ground(width)

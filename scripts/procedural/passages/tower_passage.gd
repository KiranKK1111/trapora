class_name TowerPassage
extends Passage
## A climb above a bed of thorns.


func _init() -> void:
	super(&"climb", 2, 9)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < Playfield.FLOOR_ROW:
		to.climb(-6)
	to.ground(3)
	var steps: int = random.between(2, 3)
	var start: int = to.column
	for index: int in steps:
		to.ledge(start + index * 5, to.row - 2 * (index + 1), 3)
		to.glimmer_line(start + index * 5, to.row - 2 * (index + 1) - 1, 3)
	to.thorns(start + 3, steps * 5 - 4)
	to.ground(steps * 5)
	to.ground(3)

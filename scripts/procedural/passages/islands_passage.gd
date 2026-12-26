class_name IslandsPassage
extends Passage
## Floating ground above a wide pit.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"gap", 1, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	var height: int = to.row
	to.gap(2)
	for index: int in random.between(3, 5):
		var width: int = random.between(3, 4) if difficulty < 45 else random.between(2, 3)
		to.ledge(to.column, height, width)
		to.glimmer(to.column + width / 2, height - 1)
		var change: int = random.between(-2, 2)
		var next_height: int = clampi(height + change, LapBuilder.HIGHEST_ROW, Playfield.FLOOR_ROW - 1)
		to.gap(width + (2 if next_height < height else random.between(2, 3)))
		height = next_height
	to.climb(to.row - clampi(height + 1, to.row - 1, Playfield.FLOOR_ROW))
	to.ground(3)

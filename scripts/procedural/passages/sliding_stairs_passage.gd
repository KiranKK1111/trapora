class_name SlidingStairsPassage
extends Passage
## Stairs that are gone as soon as they were useful.


func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	if to.row < LapBuilder.HIGHEST_ROW + 4:
		to.climb(-4)
		to.ground(3)
	to.ground(3)
	var hasty: int = random.between(1, 3)
	for index: int in 4:
		to.climb(1)
		to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.STEP, 0, PieceTrigger.NEAR if index == hasty else PieceTrigger.STEP, 70)
		to.glimmer(to.column - 1, to.row - 2)
	to.ground(5)

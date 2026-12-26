class_name ShrinkingGroundPassage
extends Passage
## An island that gets smaller from both ends.


func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.ground(3)
	to.gap(2)
	var count: int = random.between(4, 5)
	for index: int in count:
		var is_last: bool = index == count - 1
		to.glimmer(to.column, to.row - 1)
		to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR if is_last else PieceTrigger.STEP, 250,
				PieceTrigger.NEAR if index >= count - 2 else PieceTrigger.STEP, 190 if is_last else 40)
	to.gap(1)
	to.ground(5)

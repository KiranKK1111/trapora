class_name FlyingStepsPassage
extends Passage
## A pit without a bridge. But there are moths, and moths have backs.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 4)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-2)
	to.sign_twice(to.column, &"mind_moths", &"sorry_moths")
	to.ground(4)
	var count: int = random.between(2, 2 + difficulty / 60)
	to.gap(2)
	for index: int in count:
		to.piece(PieceTypes.FLYER, Rect2i(to.column, to.row - 2, 3, 1), Vector2i.ZERO, 30, random.between(0, 9) * 10)
		to.glimmer(to.column + 1, to.row - 4)
		to.gap(3)
	to.gap(1)
	to.ground(5)

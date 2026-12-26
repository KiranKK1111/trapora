class_name StatueGamePassage
extends Passage
## A stone face that sleeps with one ear open. As long as it looks, nobody moves.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"dont_move", &"it_saw_you")
	to.ground(8)
	to.piece(PieceTypes.WATCHER, Rect2i(to.column, to.row - 3, 2, 3), Vector2i.ZERO, random.between(34, 42) - difficulty / 20, random.between(0, 4) * 10, &"", 520)
	to.ground(3)
	if random.chance(30 + difficulty / 2):
		to.gap(2)
	else:
		to.thorns(to.column, 1)
	to.glimmer_line(to.column + 2, to.row - 1, 4)
	to.ground(8)

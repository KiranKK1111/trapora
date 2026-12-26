class_name MovingDayPassage
extends Passage
## A floor that runs backwards, and a piano that comes down.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 6)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"moving_day", &"fragile")
	to.ground(4)
	var length: int = random.between(14, 17)
	to.piece(PieceTypes.PIANO, Rect2i(to.column, 0, length, to.row), Vector2i.ZERO, random.between(9, 12), 4)
	to.belt(length / 2, -1, random.between(13, 17))
	to.ground(2)
	to.belt(length - length / 2 - 2, -1, random.between(13, 17) + difficulty / 25)
	to.glimmer_line(to.column - 8, to.row - 1, 6)
	to.ground(4)

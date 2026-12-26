class_name PianoStreetPassage
extends Passage
## A quiet street. Somebody is moving house on the fifth floor.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"quiet_street", &"music_lesson")
	to.ground(3)
	var length: int = random.between(18, 22)
	to.piece(PieceTypes.PIANO, Rect2i(to.column, 0, length, to.row), Vector2i.ZERO, random.between(8, 11), random.between(3, 4) + difficulty / 60)
	var end: int = to.column + length
	to.ground(5)
	while to.column < end - 4:
		if random.chance(35):
			to.gap(2)
		elif random.chance(40):
			to.thorns(to.column, 1)
		to.ground(random.between(4, 5))
		to.glimmer_line(to.column - 3, to.row - 1, 2)
	to.ground(maxi(end - to.column, 0) + 3)

class_name EchoWalkPassage
extends Passage
## Somebody does everything the player does, only a moment later.


func _init() -> void:
	super(TRICK, 4)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.sign_twice(to.column, &"behind_you", &"still_behind")
	to.ground(5)
	var start: int = to.column
	for index: int in random.between(3, 4):
		match random.between(0, 2):
			0:
				to.gap(random.between(2, 3))
				to.ground(4)
			1:
				to.ground(1)
				to.thorns(to.column, 1)
				to.ground(5)
			2:
				var step: int = to.climb(random.between(1, 2))
				to.ground(4)
				to.climb(-step)
				to.ground(2)
		to.glimmer_line(to.column - 2, to.row - 1, 2)
	to.piece(PieceTypes.ECHO, Rect2i(start, 0, to.column - start, Playfield.FLOOR_ROW))
	to.ground(4)

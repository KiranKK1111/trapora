class_name GhostWalkPassage
extends Passage
## Ghosts that only come closer behind the player's back. They are out at night.


func _init() -> void:
	super(TRICK, 1)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(4)
	var length: int = random.between(16, 20)
	var start: int = to.column
	var top: int = to.row - 5
	to.round = PieceSpec.Round.FIRST
	to.piece(PieceTypes.GHOST, Rect2i(start, top, length, 5), Vector2i.ZERO, 0, 0)
	to.round = PieceSpec.Round.AGAIN
	to.piece(PieceTypes.GHOST, Rect2i(start, top, length, 5), Vector2i.ZERO, 0, 45)
	to.round = PieceSpec.Round.ALWAYS
	if difficulty > 50:
		to.piece(PieceTypes.GHOST, Rect2i(start + 6, top, length - 6, 5), Vector2i.ZERO, 0, 80)
	to.ground(6)
	while to.column < start + length - 4:
		match random.between(0, 2):
			0:
				to.gap(2)
			1:
				to.thorns(to.column, 1)
				to.ground(1)
			2:
				to.glimmer_line(to.column, to.row - 1, 3)
		to.ground(random.between(3, 4))
	to.ground(maxi(start + length - to.column, 0) + 3)

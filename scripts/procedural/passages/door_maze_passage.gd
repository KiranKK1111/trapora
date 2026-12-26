class_name DoorMazePassage
extends Passage
## Three doors in front of a wall. One leads over it, the others lead back to the beginning.


func _init() -> void:
	super(TRICK, 3)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.sign_twice(to.column, &"pick_one", &"pick_other")
	to.ground(4)
	var start: int = to.column
	var right: int = random.between(0, 2)
	var other: int = (right + random.between(1, 2)) % 3
	for index: int in 3:
		var door := Rect2i(start + 2 + index * 4, to.row - 2, 1, 2)
		for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
			to.round = turn
			var is_right: bool = index == (right if turn == PieceSpec.Round.FIRST else other)
			var goal: int = start + 17 if is_right else start
			to.piece(PieceTypes.PORTAL, door, Vector2i(goal - door.position.x, 0))
	to.round = PieceSpec.Round.ALWAYS
	to.ground(13)
	to.wall(2, 6)
	to.ground(6)

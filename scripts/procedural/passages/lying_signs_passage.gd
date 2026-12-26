class_name LyingSignsPassage
extends Passage
## Signs that promise things. One of them even tells the truth, but not the same one twice.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 1, 11)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(2)
	var jokes: Array[int] = [0, 1, 2]
	for turn: int in 2:
		match jokes.pop_at(random.between(0, jokes.size() - 1)):
			0:
				# The danger is where the sign says safe. Next time it is behind it.
				to.sign_twice(to.column, &"safe", &"really_safe")
				to.ground(2)
				to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR, 10, PieceTrigger.NEVER, 0)
				to.ground(1)
				to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.NEAR, 30)
			1:
				# Jumping where the sign says so hurts the head.
				to.sign_twice(to.column, &"jump", &"dont_jump")
				to.ground(2)
				to.round = PieceSpec.Round.FIRST
				to.piece(PieceTypes.CRUSHER, Rect2i(to.column, to.row - 7, 2, 2), Vector2i(0, 5), 0, 0, PieceTrigger.AIR, 60)
				to.round = PieceSpec.Round.AGAIN
				to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 2, 1))
				to.round = PieceSpec.Round.ALWAYS
				to.ground(4)
			2:
				# Nothing at all happens here, which is the worst of all.
				to.sign_twice(to.column, &"danger", &"still_nothing")
				to.ground(3)
				to.glimmer_line(to.column, to.row - 1, 3)
				to.round = PieceSpec.Round.ALWAYS
				to.piece(PieceTypes.CRUSHER, Rect2i(to.column, to.row - 7, 2, 2), Vector2i(0, 5), 3, 0, PieceTrigger.NEAR, 10)
				to.ground(4)
		to.ground(3)

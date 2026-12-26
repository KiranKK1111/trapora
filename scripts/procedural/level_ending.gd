class_name LevelEnding
extends RefCounted
## The last steps before the exit. Every level ends with a different joke, and knowing it does not help twice.

enum Kind { PLAIN, THORNS, STONE, PIT, THREE_DOORS, BOULDER, GLOVE, CARD }

const TOTAL: int = 8


## Builds the ground that leads to the exit. The caller adds the last free columns, on which the exit stands.
static func build(to: LapBuilder, random: SeededRandom, kind: Kind) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(4)
	match kind:
		Kind.THORNS:
			for turn: int in 2:
				to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
				to.piece(PieceTypes.AMBUSHER, Rect2i(to.column + 3 - turn * 2, to.row - 1, 1, 1))
			to.round = PieceSpec.Round.ALWAYS
			to.ground(5)
		Kind.STONE:
			for turn: int in 2:
				to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
				to.piece(PieceTypes.CRUSHER, Rect2i(to.column + 1 + turn * 2, to.row - 7, 2, 2), Vector2i(0, 5), 0, 0, PieceTrigger.NEAR, random.between(5, 40))
			to.round = PieceSpec.Round.ALWAYS
			to.ground(6)
		Kind.PIT:
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR, random.between(20, 70), PieceTrigger.NEVER, 0)
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEVER, 0, PieceTrigger.AIR, 150)
			to.ground(2)
		Kind.THREE_DOORS:
			for index: int in 2:
				to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column + 1, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, &"", random.between(80, 130))
				to.ground(2)
				to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR if index == 0 else PieceTrigger.NEVER, 15,
						PieceTrigger.NEVER if index == 0 else PieceTrigger.NEAR, 15)
				to.ground(2)
		Kind.BOULDER:
			to.piece(PieceTypes.ROLLER, Rect2i(to.column - 2, to.row - 1, 14, 1), Vector2i(-1, 0), 0, 0, &"", 60)
			to.ground(12)
		Kind.GLOVE:
			# The first door hits, the next time it lets the player pass and pushes them to the exit.
			to.ground(3)
			for turn: int in 2:
				to.round = PieceSpec.Round.FIRST if turn == 0 else PieceSpec.Round.AGAIN
				to.piece(PieceTypes.PUNCHER, Rect2i(to.column + 2, to.row - 2, 1, 2), Vector2i(-2 + turn * 5, 0), 0, 0,
						&"" if turn == 0 else PuncherModel.LATE, random.between(60, 100))
			to.round = PieceSpec.Round.ALWAYS
			to.ground(8)
		Kind.CARD:
			to.piece(PieceTypes.PRANK, Rect2i(to.column, to.row - 6, 9, 6), Vector2i.ZERO, 0, 0, PrankModel.CARD)
			to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column + 1, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, &"", 30)
			to.ground(7)
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR, 40, PieceTrigger.NEVER, 0)
			to.ground(3)

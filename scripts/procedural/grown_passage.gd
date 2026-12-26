class_name GrownPassage
extends Passage
## A trick the player knows well by now. It shows its other side first, and when it seems to be over, it is not.

const STINGS: int = 7

var _base: Passage


func _init(base: Passage) -> void:
	super(TRICK, base.first_level, base.weight)
	_base = base


func get_id() -> StringName:
	return StringName("%s_grown" % _base.get_id())


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	var first: int = to.lap.pieces.size()
	_base.build(to, random, difficulty)
	for piece: PieceSpec in to.lap.pieces.slice(first):
		# The signs stay. They tell the story of the second visit only to those who had a first one.
		if piece.round != PieceSpec.Round.ALWAYS and piece.type != PieceTypes.SIGN:
			piece.round = PieceSpec.Round.AGAIN if piece.round == PieceSpec.Round.FIRST else PieceSpec.Round.FIRST
	_add_sting(to, random)


## A small surprise at the moment when everybody relaxes.
func _add_sting(to: LapBuilder, random: SeededRandom) -> void:
	to.ground(2)
	var is_first: bool = random.chance(60)
	var turn: PieceSpec.Round = PieceSpec.Round.FIRST if is_first else PieceSpec.Round.AGAIN
	match random.between(0, STINGS - 1):
		0:
			to.round = turn
			to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
			to.round = PieceSpec.Round.ALWAYS
			to.ground(4)
		1:
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR if is_first else PieceTrigger.STEP, 25, PieceTrigger.STEP if is_first else PieceTrigger.NEAR, 60)
			to.ground(4)
		2:
			to.piece(PieceTypes.PUNCHER, Rect2i(to.column, to.row - 2, 1, 2), Vector2i(3, 0), 0, 0, PuncherModel.LATE, 55)
			to.ground(10)
		3:
			to.piece(PieceTypes.FAKE_DOOR, Rect2i(to.column, to.row - 2, 1, 2), Vector2i.ZERO, 0, 0, FakeDoorModel.LANTERN if random.chance(50) else &"", 80)
			to.ground(2)
			to.twisted_ground(2, Vector2i(0, 12), PieceTrigger.NEAR if is_first else PieceTrigger.NEVER, 20, PieceTrigger.NEVER if is_first else PieceTrigger.NEAR, 20)
			to.ground(3)
		4:
			to.round = turn
			to.piece(PieceTypes.CAKE, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 9, 0, &"", 170)
			to.round = PieceSpec.Round.AGAIN if is_first else PieceSpec.Round.FIRST
			to.piece(PieceTypes.CAKE, Rect2i(to.column + 1, to.row - 1, 1, 1), Vector2i.ZERO, 9, 0, CakeModel.PARTY, 170)
			to.round = PieceSpec.Round.ALWAYS
			to.ground(6)
		5:
			to.piece(PieceTypes.SNEAKY_THORNS, Rect2i(to.column + 6, to.row - 1, 1, 1), Vector2i(-4 if is_first else 0, 0 if is_first else 2), 0, 0, PieceTrigger.NEAR, 260)
			to.ground(9)
		6:
			to.round = turn
			to.piece(PieceTypes.PEEL, Rect2i(to.column, to.row - 1, 1, 1))
			to.round = PieceSpec.Round.ALWAYS
			to.ground(8)

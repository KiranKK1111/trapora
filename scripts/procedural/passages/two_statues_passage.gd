class_name TwoStatuesPassage
extends Passage
## Two stone faces that take turns with sleeping.


func _init() -> void:
	super(TRICK, 6)


func build(to: LapBuilder, random: SeededRandom, _difficulty: int) -> void:
	to.climb(-Playfield.ROWS)
	to.ground(7)
	var period: int = random.between(38, 44)
	for index: int in 2:
		to.piece(PieceTypes.WATCHER, Rect2i(to.column, to.row - 3, 2, 3), Vector2i.ZERO, period, index * 50, &"", 400)
		to.ground(5)
		to.round = PieceSpec.Round.AGAIN if index == 0 else PieceSpec.Round.FIRST
		to.piece(PieceTypes.AMBUSHER, Rect2i(to.column, to.row - 1, 1, 1))
		to.round = PieceSpec.Round.ALWAYS
		to.glimmer_line(to.column + 1, to.row - 1, 4)
		to.ground(8)

class_name ThunderFieldPassage
extends Passage
## Lightning strikes the same places again and again. It only happens in a storm.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(TRICK, 1)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(4)
	var beat: int = random.between(22, 28)
	for index: int in random.between(4, 5 + difficulty / 50):
		to.piece(PieceTypes.BOLT, Rect2i(to.column + 1, 0, 1, to.row), Vector2i.ZERO, beat, (index * 30 + random.between(0, 1) * 15) % 100)
		to.glimmer(to.column + 1, to.row - 1)
		if index % 2 == 1 and random.chance(30 + difficulty / 2):
			to.ground(3)
			to.gap(2)
		to.ground(random.between(3, 4))
	to.ground(2)

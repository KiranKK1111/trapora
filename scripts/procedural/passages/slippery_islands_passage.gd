class_name SlipperyIslandsPassage
extends Passage
## Islands that would rather not be landed on.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"trick", 2, 10)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	var height: int = to.row
	to.gap(2)
	var odd: int = random.between(0, 2)
	for index: int in 3:
		var cells := Rect2i(to.column, height, 3, 1)
		var trigger: StringName = PieceTrigger.AIR if index == odd or random.chance(difficulty / 2) else PieceTrigger.NEVER
		var travel: Vector2i = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)][random.between(0, 3)]
		to.piece(PieceTypes.SHIFTER, cells, travel, 0, 0, trigger, random.between(80, 170))
		to.glimmer(to.column + 1, height - 2)
		to.gap(3 + 3)
	to.ground(3)

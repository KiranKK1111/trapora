class_name GiftRowPassage
extends Passage
## Boxes to hit from below. Most of them hold something good.

@warning_ignore_start("integer_division")
func _init() -> void:
	super(&"treat", 1, 11)


func build(to: LapBuilder, random: SeededRandom, difficulty: int) -> void:
	to.ground(2)
	var good: Array[StringName] = [&"glimmers", &"glimmers", &"berry", &"dandelion", &"star", &"fruit"]
	for index: int in random.between(2, 3):
		var content: StringName = GiftModel.THORNS if random.chance(15 + difficulty / 4) else good[random.between(0, good.size() - 1)]
		to.piece(PieceTypes.GIFT, Rect2i(to.column, to.row - 4, 1, 1), Vector2i.ZERO, 0, 0, content)
		if random.chance(40):
			to.piece(PieceTypes.HIDDEN_BLOCK, Rect2i(to.column + 1, to.row - 4, 1, 1))
		to.ground(random.between(3, 4))
	to.ground(2)

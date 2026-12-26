class_name TitleLevel
extends RefCounted
## The landscape behind the title: gentle hills, small gaps and treats, for [StrollInput] to run through.

const COLUMNS: int = 620
const TREATS: Array[StringName] = [&"fruit", &"star", &"berry", &"dandelion"]


static func create(level_seed: int) -> LevelDefinition:
	var random := SeededRandom.new(level_seed)
	var to := LapBuilder.new()
	to.climb(1)
	to.ground(14)
	var index: int = 0
	while to.column < COLUMNS:
		match index % 5:
			0:
				to.climb(random.between(1, 1))
				to.glimmer_line(to.column + 2, to.row - 1, 5)
			1:
				to.piece(PieceTypes.FOOD, Rect2i(to.column + 4, to.row - 1, 1, 1), Vector2i.ZERO, 0, 0, TREATS[random.between(0, TREATS.size() - 1)])
			2:
				to.glimmer_arc(to.column, 2, to.row)
				to.gap(2)
			3:
				to.climb(-1)
				to.ledge(to.column + 3, to.row - 4, 3)
				to.glimmer_line(to.column + 3, to.row - 5, 3)
			4:
				to.piece(PieceTypes.BOUNCER, Rect2i(to.column + 5, to.row - 1, 2, 1))
				to.glimmer_arc(to.column + 6, 5, to.row - 5)
		to.ground(random.between(8, 12))
		index += 1
	to.climb(-Playfield.ROWS)
	to.ground(16)
	var level: LevelDefinition = to.finish()
	level.id = &"title"
	level.title = "Title"
	level.spawn = Vector2i(6, Playfield.FLOOR_ROW - 2)
	level.exit = Vector2i(level.columns - 3, Playfield.FLOOR_ROW - 1)
	return level

class_name LapBuilder
extends RefCounted
## Lays out one lap from left to right. Passages use it to place ground, gaps and pieces at the cursor.

const HIGHEST_ROW: int = 8

var lap := LevelDefinition.new()
## Next free column.
var column: int = 0
## Row of the ground surface.
var row: int = Playfield.FLOOR_ROW

var _wished_glimmers: Array[Vector2i] = []


func ground(width: int) -> void:
	var last: PlatformSpec = lap.platforms.back() if not lap.platforms.is_empty() else null
	if last != null and last.cells.end == Vector2i(column, Playfield.ROWS) and last.cells.position.y == row:
		last.cells.size.x += width
	else:
		block(Rect2i(column, row, width, Playfield.ROWS - row))
	column += width


func gap(width: int) -> void:
	column += width


## Raises the ground by the given rows, or lowers it with a negative number. Returns the actual change.
func climb(rows: int) -> int:
	var before: int = row
	row = clampi(row - rows, HIGHEST_ROW, Playfield.FLOOR_ROW)
	return before - row


func block(cells: Rect2i) -> void:
	var platform := PlatformSpec.new()
	platform.id = StringName("block_%d" % lap.platforms.size())
	platform.cells = cells
	lap.platforms.append(platform)


func ledge(at_column: int, at_row: int, width: int) -> void:
	block(Rect2i(at_column, at_row, width, 1))


## Thorns standing on the ground at the cursor's height.
func thorns(at_column: int, width: int) -> void:
	lap.spikes.append(Rect2i(at_column, row - 1, width, 1))


func piece(type: StringName, cells: Rect2i, travel: Vector2i = Vector2i.ZERO, period: int = 0, phase: int = 0,
		variant: StringName = &"", reach: int = 0) -> void:
	lap.pieces.append(PieceSpec.create(type, cells, travel, period, phase, variant, reach))


## Ground that looks solid but moves by [param travel] cells when [param trigger] happens. Moves the cursor on.
func trick_ground(width: int, travel: Vector2i, trigger: StringName, reach: int = 0) -> void:
	piece(PieceTypes.SHIFTER, Rect2i(column, row, width, Playfield.ROWS - row), travel, 0, 0, trigger, reach)
	column += width


func glimmer(at_column: int, at_row: int) -> void:
	_wished_glimmers.append(Vector2i(at_column, at_row))


func glimmer_line(from_column: int, at_row: int, count: int) -> void:
	for index: int in count:
		glimmer(from_column + index, at_row)


## A curve that shows how to jump across.
func glimmer_arc(from_column: int, width: int, base_row: int) -> void:
	for index: int in width:
		var edge: int = mini(index, width - 1 - index)
		glimmer(from_column + index, base_row - 1 - mini(edge, 1))


## Ends the lap. Glimmers that ended up inside something solid are left out.
func finish() -> LevelDefinition:
	lap.columns = column
	for cell: Vector2i in _wished_glimmers:
		if not lap.platforms.any(func(platform: PlatformSpec) -> bool: return platform.cells.has_point(cell)):
			lap.glimmers.append(cell)
	return lap

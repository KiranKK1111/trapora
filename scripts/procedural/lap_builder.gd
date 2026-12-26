class_name LapBuilder
extends RefCounted
## Lays out one lap from left to right. Passages use it to place ground, gaps and pieces at the cursor.

const HIGHEST_ROW: int = 8

var lap := LevelDefinition.new()
## Next free column.
var column: int = 0
## Row of the ground surface.
var row: int = Playfield.FLOOR_ROW
## Pieces added from now on belong to this round.
var round: PieceSpec.Round = PieceSpec.Round.ALWAYS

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


## Continues the ground at a certain row, higher than [method climb] allows.
func rise_to(new_row: int) -> void:
	row = new_row


## Ground that moves whoever stands on it, see [BeltModel]. The pace is in steps of 10 pixels per second.
func belt(width: int, direction: int, pace: int, variant: StringName = &"") -> void:
	block(Rect2i(column, row + 1, width, Playfield.ROWS - row - 1))
	belt_only(width, direction, pace, variant)


## Another belt in the same place, for the other round.
func belt_only(width: int, direction: int, pace: int, variant: StringName = &"") -> void:
	piece(PieceTypes.BELT, Rect2i(column, row, width, 1), Vector2i(direction, 0), pace, 0, variant)
	column += width


## Ground that is too high to jump on. The way goes on at the old height.
func wall(width: int, height: int) -> void:
	var before: int = row
	rise_to(row - height)
	ground(width)
	rise_to(before)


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
	var spec: PieceSpec = PieceSpec.create(type, cells, travel, period, phase, variant, reach)
	spec.round = round
	lap.pieces.append(spec)


## Ground that looks solid but moves by [param travel] cells when [param trigger] happens. Moves the cursor on.
func trick_ground(width: int, travel: Vector2i, trigger: StringName, reach: int = 0) -> void:
	piece(PieceTypes.SHIFTER, Rect2i(column, row, width, Playfield.ROWS - row), travel, 0, 0, trigger, reach)
	column += width


## Trick ground that does something else once the player has died in this lap.
func twisted_ground(width: int, travel: Vector2i, first: StringName, first_reach: int, again: StringName, again_reach: int,
		other_travel: Vector2i = travel) -> void:
	round = PieceSpec.Round.FIRST
	trick_ground(width, travel, first, first_reach)
	column -= width
	round = PieceSpec.Round.AGAIN
	trick_ground(width, other_travel, again, again_reach)
	round = PieceSpec.Round.ALWAYS


## A signpost. The text changes once the player has died in this lap.
func sign_twice(at_column: int, first: StringName, again: StringName) -> void:
	for turn: PieceSpec.Round in [PieceSpec.Round.FIRST, PieceSpec.Round.AGAIN]:
		round = turn
		piece(PieceTypes.SIGN, Rect2i(at_column, row - 2, 2, 2), Vector2i.ZERO, 0, 0, first if turn == PieceSpec.Round.FIRST else again)
	round = PieceSpec.Round.ALWAYS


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

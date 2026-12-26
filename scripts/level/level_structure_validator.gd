class_name LevelStructureValidator
extends RefCounted
## Checks that a level is well formed. It does not check that the exit can be reached.

const OUT_OF_BOUNDS := &"out_of_bounds"
const BAD_PLATFORM_ID := &"bad_platform_id"
const OVERLAP := &"overlap"
const IN_CONTROL_BAND := &"in_control_band"
const UNSUPPORTED := &"unsupported"
const UNSAFE_SPAWN := &"unsafe_spawn"
const LEAKING := &"leaking"

## Cells around the spawn that must be free of spikes.
const SPAWN_CLEARANCE: int = 2

var _columns: int
var _solid: Dictionary[Vector2i, StringName] = {}


func check(level: LevelDefinition) -> Array[LevelIssue]:
	var issues: Array[LevelIssue] = []
	_columns = level.columns
	_solid.clear()
	_check_platforms(level, issues)
	_check_piece("exit", level.get_exit_cells(), issues)
	for spikes: Rect2i in level.spikes:
		_check_piece("spikes", spikes, issues)
	for lap: int in level.get_lap_count():
		_check_piece("start of lap %d" % (lap + 1), Rect2i(level.get_lap_start(lap), Vector2i.ONE), issues)
		_check_start_safety(level.get_lap_start(lap), level, issues)
	for cells: Rect2i in level.waters:
		_check_water(cells, issues)
	for rift: LevelDefinition in level.rifts:
		issues.append_array(check(rift))
	if level.finale != null:
		issues.append_array(check(level.get_finale()))
	return issues


func _check_platforms(level: LevelDefinition, issues: Array[LevelIssue]) -> void:
	var seen: Dictionary[StringName, bool] = {}
	for index: int in level.platforms.size():
		var platform: PlatformSpec = level.platforms[index]
		if platform.id.is_empty() or seen.has(platform.id):
			issues.append(LevelIssue.new(BAD_PLATFORM_ID, "platform %d has id '%s'" % [index, platform.id]))
		seen[platform.id] = true
		if _check_bounds("platform '%s'" % platform.id, platform.cells, issues):
			_fill(platform, issues)


func _fill(platform: PlatformSpec, issues: Array[LevelIssue]) -> void:
	for x: int in range(platform.cells.position.x, platform.cells.end.x):
		for y: int in range(platform.cells.position.y, platform.cells.end.y):
			var cell := Vector2i(x, y)
			if _solid.has(cell):
				issues.append(LevelIssue.new(OVERLAP, "'%s' and '%s'" % [platform.id, _solid[cell]]))
				return
			_solid[cell] = platform.id


## Checks something that stands on a platform.
func _check_piece(label: String, cells: Rect2i, issues: Array[LevelIssue]) -> void:
	if not _check_bounds(label, cells, issues):
		return
	if cells.end.y > Playfield.FLOOR_ROW:
		issues.append(LevelIssue.new(IN_CONTROL_BAND, "%s at %s" % [label, cells]))
	for x: int in range(cells.position.x, cells.end.x):
		for y: int in range(cells.position.y, cells.end.y):
			if _solid.has(Vector2i(x, y)):
				issues.append(LevelIssue.new(OVERLAP, "%s is inside '%s'" % [label, _solid[Vector2i(x, y)]]))
		if not _solid.has(Vector2i(x, cells.end.y)):
			issues.append(LevelIssue.new(UNSUPPORTED, "%s has no floor at column %d" % [label, x]))


## Water needs a shore on both sides, except where the level ends. Below, it may reach into the unknown.
func _check_water(cells: Rect2i, issues: Array[LevelIssue]) -> void:
	if not _check_bounds("water", cells, issues):
		return
	for x: int in [cells.position.x - 1, cells.end.x]:
		if x < 0 or x >= _columns:
			continue
		for y: int in range(cells.position.y, cells.end.y):
			if not _solid.has(Vector2i(x, y)):
				issues.append(LevelIssue.new(LEAKING, "water has no shore at %s" % Vector2i(x, y)))
				break


func _check_bounds(label: String, cells: Rect2i, issues: Array[LevelIssue]) -> bool:
	if cells.has_area() and Rect2i(0, 0, _columns, Playfield.ROWS).encloses(cells):
		return true
	issues.append(LevelIssue.new(OUT_OF_BOUNDS, "%s at %s" % [label, cells]))
	return false


func _check_start_safety(start: Vector2i, level: LevelDefinition, issues: Array[LevelIssue]) -> void:
	var safe_area: Rect2i = Rect2i(start, Vector2i.ONE).grow(SPAWN_CLEARANCE)
	for spikes: Rect2i in level.spikes:
		if safe_area.intersects(spikes):
			issues.append(LevelIssue.new(UNSAFE_SPAWN, "spikes at %s" % spikes))
	for piece: PieceSpec in level.pieces:
		# The ruler of an arena owns all of it, and gives the player a moment.
		if not level.is_arena and safe_area.intersects(piece.cells):
			issues.append(LevelIssue.new(UNSAFE_SPAWN, "%s at %s" % [piece.type, piece.cells]))
	if safe_area.intersects(level.get_exit_cells()):
		issues.append(LevelIssue.new(UNSAFE_SPAWN, "exit is next to the start"))

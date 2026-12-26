class_name LevelAssembler
extends RefCounted
## Turns a validated [LevelDefinition] into the nodes that show it.

## Only blocks this close to the door need to cast shadows from its light, in cells.
const SHADOW_REACH: int = 9

var _theme: WorldTheme


func _init(theme: WorldTheme) -> void:
	_theme = theme


## [param models] are the running pieces of the level, in the order of its definition.
func build(level: LevelDefinition, models: Array[PieceModel]) -> LevelRuntime:
	var runtime := LevelRuntime.new()
	runtime.name = "Level"
	for lap: int in level.get_lap_count():
		runtime.add_lantern(LapLantern.new(level.get_lap_start(lap), _theme))
	# An exit that runs away brings its own door.
	if not level.pieces.any(func(piece: PieceSpec) -> bool: return piece.type == PieceTypes.RUNAWAY_DOOR):
		runtime.add_child(ExitDoor.new(level.exit, _theme))
	for model: PieceModel in models:
		if PieceViews.is_behind_ground(model.spec.type):
			runtime.add_piece(PieceViews.create(model, _theme))
	for platform: PlatformSpec in level.platforms:
		runtime.add_child(_create_block(platform, level))
	for cells: Rect2i in level.spikes:
		runtime.add_child(SpikeStrip.new(cells, _theme))
	for model: PieceModel in models:
		if not PieceViews.is_behind_ground(model.spec.type):
			runtime.add_piece(PieceViews.create(model, _theme))
	runtime.add_glimmers(GlimmerField.new(level.glimmers))
	return runtime


func _create_block(platform: PlatformSpec, level: LevelDefinition) -> PlatformSkin:
	var area: Rect2 = Playfield.to_pixels(platform.cells)
	var open_sides: Array[bool] = [
		platform.cells.position.x == 0,
		platform.cells.end.x == level.columns,
		platform.cells.end.y == Playfield.ROWS,
	]
	var skin := PlatformSkin.new(area.size, _theme, String(platform.id).hash(), open_sides, _is_resting(platform, level),
			[_is_bare(platform, platform.cells.position.x - 1, level), _is_bare(platform, platform.cells.end.x, level)], _find_thorny(platform, level))
	skin.name = String(platform.id)
	skin.position = area.position
	if platform.cells.grow(SHADOW_REACH).has_point(level.exit):
		skin.add_child(_create_occluder(area.size))
	return skin


func _is_resting(platform: PlatformSpec, level: LevelDefinition) -> bool:
	var below := Rect2i(platform.cells.position.x, platform.cells.end.y, platform.cells.size.x, 1)
	return level.platforms.any(func(other: PlatformSpec) -> bool: return other.cells.encloses(below))


## Whether the upper corner of a block is free on one side. Trick ground counts as solid, or its edge would give it away.
func _is_bare(platform: PlatformSpec, column: int, level: LevelDefinition) -> bool:
	var beside := Vector2i(column, platform.cells.position.y)
	if level.platforms.any(func(other: PlatformSpec) -> bool: return other.cells.has_point(beside)):
		return false
	return not level.pieces.any(func(piece: PieceSpec) -> bool: return piece.type == PieceTypes.SHIFTER and piece.cells.has_point(beside))


## Where thorns stand or hide on the block, in pixels from its left end.
func _find_thorny(platform: PlatformSpec, level: LevelDefinition) -> Array[Vector2]:
	var thorny: Array[Rect2i] = level.spikes.duplicate()
	for piece: PieceSpec in level.pieces:
		if piece.type == PieceTypes.AMBUSHER or piece.type == PieceTypes.SNEAKY_THORNS:
			thorny.append(piece.cells)
	var top := Rect2i(platform.cells.position - Vector2i(0, 1), Vector2i(platform.cells.size.x, 1))
	var found: Array[Vector2] = []
	for cells: Rect2i in thorny:
		if cells.intersects(top):
			found.append(Vector2(cells.position.x - top.position.x, cells.end.x - top.position.x) * Playfield.CELL)
	return found


func _create_occluder(size: Vector2) -> LightOccluder2D:
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)])
	polygon.cull_mode = OccluderPolygon2D.CULL_CLOCKWISE
	var occluder := LightOccluder2D.new()
	occluder.occluder = polygon
	return occluder

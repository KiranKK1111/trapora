class_name LevelAssembler
extends RefCounted
## Turns a validated [LevelDefinition] into the nodes that show it.

## Only blocks this close to the door need to cast shadows from its light, in cells.
const SHADOW_REACH: int = 9

var _theme: WorldTheme
## The same world for ground that lies under water: sand and corals, or stones and weeds.
var _sunken: WorldTheme


func _init(theme: WorldTheme) -> void:
	_theme = theme
	_sunken = _create_sunken(theme)


## [param models] are the running pieces of the level, in the order of its definition.
func build(level: LevelDefinition, models: Array[PieceModel]) -> LevelRuntime:
	var runtime := LevelRuntime.new()
	runtime.name = "Level"
	for lap: int in level.get_lap_count():
		runtime.add_lantern(LapLantern.new(level.get_lap_start(lap), _theme))
	# An exit that runs away brings its own door. An arena has none: its ruler stands in the way.
	if not level.is_arena and not level.pieces.any(func(piece: PieceSpec) -> bool: return piece.type == PieceTypes.RUNAWAY_DOOR):
		runtime.add_child(ExitDoor.new(level.exit, _theme))
	for model: PieceModel in models:
		if PieceViews.is_behind_ground(model.spec.type):
			runtime.add_piece(_create_view(model, level))
	var fronts: Array[Node2D] = []
	for cells: Rect2i in level.waters:
		var water := WaterBody.new(LevelDefinition.get_wet_area(cells), _theme, cells.position.x, _find_floors(cells, level))
		runtime.add_child(water)
		runtime.move_child(water, 0)
		fronts.append(water.create_front())
	for platform: PlatformSpec in level.platforms:
		runtime.add_block(_create_block(platform, level))
	for cells: Rect2i in level.spikes:
		runtime.add_child(SpikeStrip.new(cells, _theme))
	for model: PieceModel in models:
		if not PieceViews.is_behind_ground(model.spec.type):
			runtime.add_piece(_create_view(model, level))
	runtime.add_glimmers(GlimmerField.new(level.glimmers))
	for front: Node2D in fronts:
		runtime.add_child(front)
	return runtime


func _create_block(platform: PlatformSpec, level: LevelDefinition) -> PlatformSkin:
	var area: Rect2 = Playfield.to_pixels(platform.cells)
	var open_sides: Array[bool] = [
		platform.cells.position.x == 0,
		platform.cells.end.x == level.columns,
		platform.cells.end.y == Playfield.ROWS,
	]
	var skin := PlatformSkin.new(area.size, _sunken if _is_sunken(platform, level) else _theme, String(platform.id).hash(), open_sides, _is_resting(platform, level),
			[_is_bare(platform, platform.cells.position.x - 1, level), _is_bare(platform, platform.cells.end.x, level)], _find_thorny(platform, level))
	skin.name = String(platform.id)
	skin.position = area.position
	if platform.cells.grow(SHADOW_REACH).has_point(level.exit):
		skin.add_child(_create_occluder(area.size))
	return skin


static func _create_sunken(theme: WorldTheme) -> WorldTheme:
	var sunken: WorldTheme = theme.duplicate()
	sunken.id = StringName("%s_sunken" % theme.id)
	sunken.decor = DecorPainter.Kind.REEF if theme.is_salty else DecorPainter.Kind.POND
	sunken.ground = WorldTheme.Ground.EARTH
	sunken.body_top = theme.water_deep.lerp(Color("8a7a66"), 0.42)
	sunken.body_bottom = theme.water_deep.darkened(0.55)
	sunken.stone = theme.water.lerp(Color("9a9488"), 0.55)
	sunken.cover = Color("cfae78" if theme.is_salty else "8c8558").lerp(theme.water, 0.24)
	sunken.cover_highlight = Color("fbe9bd" if theme.is_salty else "c9c08a").lerp(theme.water, 0.12)
	sunken.accent = Color("ff7a8c" if theme.is_salty else "9ab04e")
	return sunken


static func _is_sunken(platform: PlatformSpec, level: LevelDefinition) -> bool:
	return level.waters.any(func(water: Rect2i) -> bool:
		return water.has_point(platform.cells.position) and platform.cells.position.y > water.position.y)


## The upper edge of the ground below the surface, for every column.
## The great hunters need to know the ground they cross.
func _create_view(model: PieceModel, level: LevelDefinition) -> PieceView:
	var view: PieceView = PieceViews.create(model, _theme)
	if view is DoomView:
		(view as DoomView).floors = find_ground(level)
	return view


## The top of the ground at every column, or INF where there is none. A belt is ground too.
static func find_ground(level: LevelDefinition) -> PackedFloat32Array:
	var ground := PackedFloat32Array()
	ground.resize(level.columns)
	ground.fill(INF)
	for platform: PlatformSpec in level.platforms:
		if platform.cells.end.y < Playfield.ROWS:
			continue
		for column: int in range(maxi(platform.cells.position.x, 0), mini(platform.cells.end.x, level.columns)):
			ground[column] = minf(ground[column], float(platform.cells.position.y * Playfield.CELL))
	for piece: PieceSpec in level.pieces:
		if piece.type == PieceTypes.BELT:
			for column: int in range(maxi(piece.cells.position.x, 0), mini(piece.cells.end.x, level.columns)):
				ground[column] = minf(ground[column], float(piece.cells.position.y * Playfield.CELL))
	return ground


func _find_floors(water: Rect2i, level: LevelDefinition) -> PackedFloat32Array:
	var floors := PackedFloat32Array()
	floors.resize(water.size.x)
	floors.fill(float(water.size.y) * Playfield.CELL - LevelDefinition.SURFACE_DROP)
	for platform: PlatformSpec in level.platforms:
		if platform.cells.end.y < Playfield.ROWS:
			continue
		for column: int in range(maxi(platform.cells.position.x, water.position.x), mini(platform.cells.end.x, water.end.x)):
			var depth: float = (platform.cells.position.y - water.position.y) * Playfield.CELL - LevelDefinition.SURFACE_DROP
			floors[column - water.position.x] = minf(floors[column - water.position.x], maxf(depth, 0.0))
	return floors


func _is_resting(platform: PlatformSpec, level: LevelDefinition) -> bool:
	var below := Rect2i(platform.cells.position.x, platform.cells.end.y, platform.cells.size.x, 1)
	return level.platforms.any(func(other: PlatformSpec) -> bool: return other.cells.encloses(below))


## Whether the upper corner of a block is free on one side. Trick ground counts as solid, or its edge would give it away.
func _is_bare(platform: PlatformSpec, column: int, level: LevelDefinition) -> bool:
	var beside := Vector2i(column, platform.cells.position.y)
	if level.platforms.any(func(other: PlatformSpec) -> bool: return other.cells.has_point(beside)):
		return false
	return not level.pieces.any(func(piece: PieceSpec) -> bool: return piece.type in [PieceTypes.SHIFTER, PieceTypes.SLEEPER] and piece.cells.has_point(beside))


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

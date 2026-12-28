class_name Sculpture
extends RefCounted
## Draws the sculpted pictures of creatures and things, see tools/art/sculpt.gd.
##
## Every model has its own origin, mostly the ground between its feet, and its own unit. A picture is placed by saying
## where the origin is and how many pixels a unit has. All creatures look to the right.

const WHOLE := Rect2(0.0, 0.0, 1.0, 1.0)
const SOFT: Texture2D = preload("res://resources/effects/soft_dot.tres")
const SHADOW := Color(0.02, 0.01, 0.06, 0.62)
## Columns and rows, the height of a cell in units, and the middle of a cell. Has to match tools/art/sculpt/plan.gd.
const SHEETS: Dictionary[StringName, Array] = {
	&"beetle": [Vector2i(4, 2), 1.75, Vector2(0.2, 0.72)],
	&"moth": [Vector2i(3, 2), 2.35, Vector2(0.0, 0.1)],
	&"frog": [Vector2i(4, 1), 1.75, Vector2(-0.22, 0.42)],
	&"snapper": [Vector2i(4, 1), 2.35, Vector2(-0.06, 1.0)],
	&"burr": [Vector2i(4, 1), 2.0, Vector2(0.0, 0.0)],
	&"fluff": [Vector2i(4, 1), 2.5, Vector2(0.05, 1.02)],
	&"toad": [Vector2i(3, 2), 2.8, Vector2(0.0, 1.3)],
	&"owl": [Vector2i(3, 2), 3.2, Vector2(0.0, 0.05)],
	&"kettle": [Vector2i(2, 1), 2.5, Vector2(0.03, 0.92)],
	&"kettle_parts": [Vector2i(3, 1), 1.8, Vector2(0.0, 0.0)],
	&"ghost": [Vector2i(4, 1), 2.35, Vector2(0.05, 0.03)],
	&"wheel": [Vector2i(1, 1), 2.06, Vector2(0.0, 0.0)],
	&"engine_wheel": [Vector2i(1, 1), 2.06, Vector2(0.0, 0.0)],
	&"boulders": [Vector2i(4, 1), 2.1, Vector2(0.0, 0.0)],
	&"idol": [Vector2i(3, 1), 2.0, Vector2(0.0, 0.0)],
	&"statue": [Vector2i(2, 1), 3.15, Vector2(0.0, 1.5)],
	&"giant": [Vector2i(2, 1), 2.2, Vector2(0.0, -0.22)],
	&"giant_leg": [Vector2i(1, 1), 7.0, Vector2(0.0, 0.0)],
	&"stones": [Vector2i(4, 1), 1.0, Vector2(0.0, 0.0)],
	&"block": [Vector2i(1, 1), 2.0, Vector2(0.0, 0.0)],
	&"meteor": [Vector2i(1, 1), 2.2, Vector2(0.0, 0.0)],
	&"arches": [Vector2i(3, 1), 2.6, Vector2(0.0, 1.24)],
	&"coil": [Vector2i(1, 1), 1.85, Vector2(0.0, 0.75)],
	&"plates": [Vector2i(2, 1), 0.72, Vector2(0.0, 0.0)],
	&"glove": [Vector2i(1, 1), 1.6, Vector2(0.1, 0.0)],
	&"clock": [Vector2i(3, 1), 2.5, Vector2(0.0, 0.2)],
	&"mage": [Vector2i(2, 1), 3.4, Vector2(0.1, 1.55)],
	&"jester": [Vector2i(2, 1), 3.1, Vector2(0.0, 1.42)],
	&"board": [Vector2i(1, 1), 1.05, Vector2(0.0, 0.0)],
	&"post": [Vector2i(1, 1), 3.4, Vector2(0.0, 0.0)],
	&"chest": [Vector2i(3, 1), 2.0, Vector2(0.16, 0.76)],
	&"coin": [Vector2i(1, 1), 2.0, Vector2(0.0, 0.0)],
	&"gift": [Vector2i(3, 1), 2.4, Vector2(0.0, 0.16)],
	&"cake": [Vector2i(1, 1), 2.0, Vector2(0.0, 0.76)],
	&"candle": [Vector2i(1, 1), 2.0, Vector2(0.0, 0.0)],
	&"balloon": [Vector2i(1, 1), 2.2, Vector2(0.0, -0.06)],
	&"bench": [Vector2i(1, 1), 0.46, Vector2(0.0, 0.0)],
	&"food": [Vector2i(5, 2), 2.0, Vector2(0.0, 0.0)],
	&"peel": [Vector2i(1, 1), 1.6, Vector2(0.0, 0.6)],
	&"lantern": [Vector2i(2, 1), 3.3, Vector2(0.42, 1.57)],
	&"piano": [Vector2i(1, 1), 2.4, Vector2(0.0, 0.95)],
	&"raft": [Vector2i(1, 1), 1.15, Vector2(0.0, 0.0)],
	&"shards": [Vector2i(1, 1), 2.0, Vector2(0.0, -0.05)],
}

static var _pictures: Dictionary[StringName, Texture2D] = {}
static var _requested: Dictionary[StringName, bool] = {}


## Loads every picture in the background, so that nothing has to be loaded in the middle of a jump.
static func prepare() -> void:
	for sheet: StringName in SHEETS:
		if not _pictures.has(sheet) and not _requested.has(sheet):
			if ResourceLoader.load_threaded_request(SpriteBatch.FOLDER % sheet) == OK:
				_requested[sheet] = true


## Waits for running requests, which must not outlive the game, and lets go of everything.
static func finish() -> void:
	for sheet: StringName in _requested.keys():
		ResourceLoader.load_threaded_get(SpriteBatch.FOLDER % sheet)
	_requested.clear()
	_pictures.clear()


static func get_picture(sheet: StringName) -> Texture2D:
	if not _pictures.has(sheet):
		var path: String = SpriteBatch.FOLDER % sheet
		var picture: Texture2D = ResourceLoader.load_threaded_get(path) if _requested.erase(sheet) else null
		# A load in the background can fail when the device is busy. Then the picture is loaded here and now.
		_pictures[sheet] = picture if picture != null else load(path) as Texture2D
	return _pictures[sheet]


## [param place] puts the origin of the model on the canvas and may turn, stretch and mirror it. [param part] is the
## share of the cell that is shown.
static func draw(canvas: CanvasItem, sheet: StringName, cell: int, place: Transform2D, unit: float, tint: Color = Color.WHITE, part: Rect2 = WHOLE) -> void:
	var region: Rect2 = get_region(sheet, cell)
	var tall: float = SHEETS[sheet][1]
	var middle: Vector2 = SHEETS[sheet][2]
	var size := Vector2(tall * region.size.x / region.size.y, tall) * unit
	var corner: Vector2 = Vector2(middle.x, -middle.y) * unit - size * 0.5
	canvas.draw_set_transform_matrix(place)
	canvas.draw_texture_rect_region(get_picture(sheet), Rect2(corner + part.position * size, part.size * size), Rect2(region.position + part.position * region.size, part.size * region.size), tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Fills [param area] with a long picture. The ends keep their shape, the middle is stretched. [param cap] is their share.
static func draw_long(canvas: CanvasItem, sheet: StringName, cell: int, area: Rect2, cap: float, tint: Color = Color.WHITE) -> void:
	var region: Rect2 = get_region(sheet, cell)
	var end: float = minf(area.size.y * region.size.x / region.size.y * cap, area.size.x * 0.5)
	var picture: Texture2D = get_picture(sheet)
	var from: float = area.position.x
	for piece: Vector3 in [Vector3(0.0, cap, end), Vector3(cap, 1.0 - cap * 2.0, area.size.x - end * 2.0), Vector3(1.0 - cap, cap, end)]:
		canvas.draw_texture_rect_region(picture, Rect2(from, area.position.y, piece.z, area.size.y),
				Rect2(region.position.x + piece.x * region.size.x, region.position.y, piece.y * region.size.x, region.size.y), tint)
		from += piece.z


## A picture as a node of its own, with the origin of the model at its position.
static func create(sheet: StringName, cell: int, unit: float, tint: Color = Color.WHITE) -> Sprite2D:
	var region: Rect2 = get_region(sheet, cell)
	var pixels: float = region.size.y / (SHEETS[sheet][1] as float)
	var middle: Vector2 = SHEETS[sheet][2]
	var sprite := Sprite2D.new()
	sprite.texture = get_picture(sheet)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.offset = Vector2(middle.x, -middle.y) * pixels
	sprite.scale = Vector2.ONE * unit / pixels
	sprite.modulate = tint
	return sprite


static func get_region(sheet: StringName, cell: int) -> Rect2:
	var grid: Vector2i = SHEETS[sheet][0]
	var size: Vector2 = get_picture(sheet).get_size() / Vector2(grid)
	@warning_ignore("integer_division")
	return Rect2(Vector2(cell % grid.x, cell / grid.x) * size, size)


## A soft shadow on the ground.
static func draw_shadow(canvas: CanvasItem, middle: Vector2, half: float, strength: float = 1.0) -> void:
	canvas.draw_texture_rect(SOFT, Rect2(middle - Vector2(half * 1.5, 9.0), Vector2(half * 3.0, 18.0)), false, Color(SHADOW, SHADOW.a * strength))


## Light and shade that stay in place on something round that turns.
static func add_roundness(batch: PolygonBatch, center: Vector2, radius: float, strength: float = 1.0) -> void:
	var count: int = 24
	for index: int in count:
		var shape := PackedVector2Array([center])
		var colors := PackedColorArray([Color(0.0, 0.0, 0.0, 0.0)])
		for step: int in 2:
			var way := Vector2.from_angle(TAU * (index + step) / count)
			var light: float = way.dot(Vector2(0.55, -0.835))
			shape.append(center + way * radius)
			colors.append(Color(1.0, 0.96, 0.88, 0.26 * light * strength) if light > 0.0 else Color(0.03, 0.02, 0.08, -0.72 * light * strength))
		batch.add_shaded(shape, colors)

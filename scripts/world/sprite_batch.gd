class_name SpriteBatch
extends Node2D
## Draws many pictures from one baked sheet in a single call, in the colours of a world. See tools/art/bake.gd and tools/art/sculpt.gd.

const TINT: Shader = preload("res://shaders/sprite_tint.gdshader")
const FOLDER: String = "res://assets/art/%s.png"
## Columns and rows of every sheet.
const SHEETS: Dictionary[StringName, Vector2i] = {
	&"oaks": Vector2i(3, 1), &"pines": Vector2i(3, 1), &"palms": Vector2i(2, 1), &"willows": Vector2i(2, 1),
	&"acacias": Vector2i(2, 1), &"blossoms": Vector2i(2, 1), &"bamboo": Vector2i(2, 1), &"cacti": Vector2i(3, 1),
	&"deadwood": Vector2i(2, 1), &"trunks": Vector2i(2, 1), &"toadstools": Vector2i(3, 1), &"spires": Vector2i(3, 1),
	&"crystals": Vector2i(3, 1), &"mountains": Vector2i(1, 1), &"hills": Vector2i(1, 1), &"clouds": Vector2i(3, 1),
	&"islands": Vector2i(2, 1), &"planets": Vector2i(3, 1), &"asteroids": Vector2i(2, 1), &"plants": Vector2i(8, 3),
	&"corals": Vector2i(4, 2), &"fish": Vector2i(2, 4), &"beasts": Vector2i(2, 5),
	&"dunes": Vector2i(1, 1), &"turf": Vector2i(1, 2), &"springcap": Vector2i(1, 1),
	&"timber": Vector2i(1, 1), &"log": Vector2i(1, 1), &"earth": Vector2i(1, 1), &"bricks": Vector2i(1, 1), &"planks": Vector2i(1, 1),
	&"pyramid": Vector2i(1, 1), &"pagoda": Vector2i(1, 1), &"houses": Vector2i(2, 1), &"towers": Vector2i(3, 1), &"ruins": Vector2i(2, 1), &"castle": Vector2i(1, 1),
	&"windmill": Vector2i(1, 1), &"blocks": Vector2i(3, 1), &"books": Vector2i(1, 2), &"ship": Vector2i(1, 1), &"waterfall": Vector2i(1, 1), &"hive": Vector2i(1, 1),
	&"tent": Vector2i(1, 1), &"gears": Vector2i(2, 1), &"factories": Vector2i(3, 1), &"sweets": Vector2i(2, 1), &"candy_hill": Vector2i(1, 1), &"floats": Vector2i(6, 1),
	&"props": Vector2i(7, 5),
}

var picture: StringName
var _texture: Texture2D
var _points := PackedVector2Array()
var _uvs := PackedVector2Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


func _init(p_picture: StringName) -> void:
	picture = p_picture
	_texture = load(FOLDER % picture)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## Width of a picture divided by its height.
static func get_shape(sheet: StringName) -> float:
	var texture: Texture2D = load(FOLDER % sheet)
	var grid: Vector2i = SHEETS[sheet]
	return (float(texture.get_width()) / grid.x) / (float(texture.get_height()) / grid.y)


## A material with the colours of a world. [param settings] are the uniforms of the shader.
static func create_paint(settings: Dictionary[StringName, Variant]) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = TINT
	for setting: StringName in settings:
		paint.set_shader_parameter(setting, settings[setting])
	return paint


## [param foot] is the middle of the lower edge. The top swings in the wind by [param sway].
func add(cell: int, foot: Vector2, height: float, is_mirrored: bool = false, sway: float = 0.0, bright: float = 1.0, far: float = 0.0, alpha: float = 1.0) -> void:
	var half: float = height * get_shape(picture) * 0.5
	add_rect(cell, Rect2(foot.x - half, foot.y - height, half * 2.0, height), is_mirrored, sway, bright, far, alpha)


func add_rect(cell: int, area: Rect2, is_mirrored: bool = false, sway: float = 0.0, bright: float = 1.0, far: float = 0.0, alpha: float = 1.0) -> void:
	var from: Vector2 = Vector2(0.0, 1.0) if not is_mirrored else Vector2(1.0, 0.0)
	add_corners(cell, PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]),
			PackedVector2Array([Vector2(from.x, 0.0), Vector2(from.y, 0.0), Vector2(from.y, 1.0), Vector2(from.x, 1.0)]), sway, bright, far, alpha)


## Repeats a cell sideways between two places. Short pieces let the wind run along the strip.
func add_strip(cell: int, from: float, to: float, top: float, height: float, sway: float) -> void:
	var width: float = height * get_shape(picture)
	var piece: float = width / 4.0
	var index: int = floori(from / piece)
	while index * piece < to:
		var left: float = maxf(index * piece, from)
		var right: float = minf((index + 1) * piece, to)
		var origin: float = floorf(index / 4.0) * width
		var a: float = (left - origin) / width
		var b: float = (right - origin) / width
		add_corners(cell, PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, top + height), Vector2(left, top + height)]),
				PackedVector2Array([Vector2(a, 0.0), Vector2(b, 0.0), Vector2(b, 1.0), Vector2(a, 1.0)]), sway, 1.0, 0.0, 1.0)
		index += 1


## Four corners, clockwise from the upper left, and where they lie in the cell.
func add_corners(cell: int, corners: PackedVector2Array, places: PackedVector2Array, sway: float, bright: float, far: float, alpha: float) -> void:
	var grid: Vector2i = SHEETS[picture]
	@warning_ignore("integer_division")
	var origin := Vector2(cell % grid.x, cell / grid.x)
	var first: int = _points.size()
	for corner: int in 4:
		_points.append(corners[corner])
		# Not quite to the border, or a line of the neighbouring picture shows.
		_uvs.append((origin + places[corner].clampf(0.004, 0.996)) / Vector2(grid))
		_colors.append(Color(sway if corner < 2 else 0.0, bright, far, alpha))
	_indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])


func _draw() -> void:
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices, _points, _colors, _uvs, PackedInt32Array(), PackedFloat32Array(), _texture.get_rid())

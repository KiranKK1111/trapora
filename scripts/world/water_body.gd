class_name WaterBody
extends Node2D
## A lake or a sea, cut open like an aquarium. This node is the water behind everything, and [method create_front] gives
## the veil in front of it. The origin is the left end of the surface. Nothing here changes how anybody swims.

const BACK: Shader = preload("res://shaders/water_back.gdshader")
const FRONT: Shader = preload("res://shaders/water_front.gdshader")
const FISH: Shader = preload("res://shaders/fish_school.gdshader")
const BUBBLES: Shader = preload("res://shaders/bubbles.gdshader")
## Waves reach above the surface.
const CREST: float = 12.0
## The sides are hidden by the shores.
const BLEED: float = 40.0
const FAR_CORALS: Array[int] = [0, 1, 2, 3, 4, 6, 6, 7]
## Its cell in the sheet with corals. It grows in lakes too.
const WEED: int = 6
const FISH_KINDS: int = 4
const FRONT_Z: int = 2

var _size: Vector2
var _theme: WorldTheme
var _rng := RandomNumberGenerator.new()


## [param floors] is the height of the ground below the surface for every column, in pixels.
func _init(area: Rect2, theme: WorldTheme, water_seed: int, floors: PackedFloat32Array) -> void:
	position = area.position
	_size = area.size
	_theme = theme
	_rng.seed = water_seed
	material = _create_paint(BACK)
	(material as ShaderMaterial).set_shader_parameter(&"area", _size)
	for row: int in 2:
		if not theme.is_salty:
			add_child(_create_stones(floors, 0.6 - row * 0.3, 0.3 - row * 0.16))
		add_child(_create_garden(floors, 0.62 - row * 0.3, 0.3 - row * 0.16))
		add_child(_create_school(floors, row))
	add_child(_create_bubbles(floors))


func _draw() -> void:
	draw_rect(Rect2(-BLEED, -CREST, _size.x + BLEED * 2.0, _size.y + CREST + BLEED), Color.WHITE)


## Everything that swims looks a little blue behind this.
func create_front() -> Node2D:
	var front := Polygon2D.new()
	front.position = position
	front.polygon = PackedVector2Array([Vector2(-2.0, -CREST), Vector2(_size.x + 2.0, -CREST), Vector2(_size.x + 2.0, _size.y), Vector2(-2.0, _size.y)])
	front.material = _create_paint(FRONT)
	front.z_index = FRONT_Z
	return front


func _create_paint(shader: Shader) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter(&"shallow", _theme.water)
	paint.set_shader_parameter(&"deep", _theme.water_deep)
	return paint


## Corals and weeds in the distance. They move slower than the ground, and the water swallows their colours.
func _create_garden(floors: PackedFloat32Array, far: float, drag: float) -> SpriteBatch:
	var garden := SpriteBatch.new(&"corals")
	garden.material = SpriteBatch.create_paint({&"is_natural": true, &"haze": _theme.water.lerp(_theme.water_deep, 0.55), &"haze_everywhere": far, &"drag": drag, &"haze_to": 99999.0})
	var x: float = -200.0
	while x < _size.x + 200.0:
		var column: int = clampi(int(x / Playfield.CELL), 0, floors.size() - 1)
		var tall: float = minf(_rng.randf_range(130.0, 300.0) * (1.15 - far * 0.5), floors[column] - 40.0)
		if tall > 70.0:
			var cell: int = FAR_CORALS[_rng.randi_range(0, FAR_CORALS.size() - 1)] if _theme.is_salty else WEED
			garden.add(cell, Vector2(x, floors[column] + 14.0), tall, _rng.randf() < 0.5, 0.3 if cell == WEED else 0.0)
		x += _rng.randf_range(90.0, 250.0)
	return garden


## Mossy stones and long grass on the ground of a lake.
func _create_stones(floors: PackedFloat32Array, far: float, drag: float) -> SpriteBatch:
	var stones := SpriteBatch.new(&"plants")
	stones.material = SpriteBatch.create_paint({&"wood": Color("8d8a7c"), &"leaf": Color("6f8f3c"), &"accent": Color("9ab04e"),
		&"haze": _theme.water.lerp(_theme.water_deep, 0.55), &"haze_everywhere": far, &"drag": drag, &"haze_to": 99999.0})
	var x: float = -160.0
	while x < _size.x + 200.0:
		var column: int = clampi(int(x / Playfield.CELL), 0, floors.size() - 1)
		var is_stone: bool = _rng.randf() < 0.55
		var tall: float = _rng.randf_range(150.0, 250.0) * (1.15 - far * 0.5)
		if floors[column] > tall:
			stones.add(DecorPainter.Plant.BOULDERS if is_stone else DecorPainter.Plant.SEAWEED, Vector2(x, floors[column] + 14.0), tall, _rng.randf() < 0.5, 0.0 if is_stone else 0.3)
		x += _rng.randf_range(110.0, 280.0)
	return stones


func _create_school(floors: PackedFloat32Array, row: int) -> Node2D:
	var school := SwimmingFish.new(_theme.water.lerp(_theme.water_deep, 0.4), Rect2(-300.0, 0.0, _size.x + 600.0, _size.y))
	var x: float = _rng.randf_range(60.0, 260.0)
	while x < _size.x:
		var floor_y: float = floors[clampi(int(x / Playfield.CELL), 0, floors.size() - 1)]
		if floor_y > 190.0:
			var kind: int = _rng.randi_range(0, FISH_KINDS - 1) + (0 if _theme.is_salty else FISH_KINDS)
			var home := Vector2(x, _rng.randf_range(70.0, floor_y - 70.0))
			for friend: int in _rng.randi_range(1, 4):
				var size: float = _rng.randf_range(34.0, 52.0) * (0.7 + row * 0.5)
				school.add(kind, home + Vector2(_rng.randf_range(-60.0, 60.0), _rng.randf_range(-34.0, 34.0)), size, _rng.randf(), _rng.randf(), 0.5 + row * 0.38)
		x += _rng.randf_range(190.0, 420.0)
	return school


func _create_bubbles(floors: PackedFloat32Array) -> Node2D:
	var bubbles := RisingBubbles.new(_size)
	for index: int in int(_size.x / 70.0):
		var x: float = _rng.randf_range(20.0, _size.x - 20.0)
		bubbles.add(Vector2(x, floors[clampi(int(x / Playfield.CELL), 0, floors.size() - 1)]), _rng)
	return bubbles


## Many fish in one call. The shader moves them.
class SwimmingFish extends Node2D:
	var _texture: Texture2D = load(SpriteBatch.FOLDER % "fish")
	var _range: Rect2
	var _points := PackedVector2Array()
	var _uvs := PackedVector2Array()
	var _colors := PackedColorArray()
	var _indices := PackedInt32Array()

	func _init(water: Color, area: Rect2) -> void:
		_range = area
		var paint := ShaderMaterial.new()
		paint.shader = FISH
		paint.set_shader_parameter(&"water", water)
		material = paint
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func add(kind: int, home: Vector2, size: float, moment: float, speed: float, clear: float) -> void:
		var first: int = _points.size()
		@warning_ignore("integer_division")
		var origin := Vector2(kind % 2, kind / 2)
		for corner: Vector2 in [Vector2(0.004, 0.004), Vector2(0.996, 0.004), Vector2(0.996, 0.996), Vector2(0.004, 0.996)]:
			_points.append(home)
			_uvs.append((origin + corner) / Vector2(SpriteBatch.SHEETS[&"fish"]))
			_colors.append(Color(moment, speed, size / 200.0, clear))
		_indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])

	func _draw() -> void:
		if not _indices.is_empty():
			# The points say nothing about where the fish are seen.
			RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, _range)
			RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices, _points, _colors, _uvs, PackedInt32Array(), PackedFloat32Array(), _texture.get_rid())


class RisingBubbles extends Node2D:
	var _size: Vector2
	var _points := PackedVector2Array()
	var _uvs := PackedVector2Array()
	var _colors := PackedColorArray()
	var _indices := PackedInt32Array()

	func _init(size: Vector2) -> void:
		_size = size
		var paint := ShaderMaterial.new()
		paint.shader = BUBBLES
		paint.set_shader_parameter(&"height", minf(size.y, 420.0) - 30.0)
		material = paint

	func add(foot: Vector2, rng: RandomNumberGenerator) -> void:
		var first: int = _points.size()
		var look := Color(rng.randf(), rng.randf(), rng.randf())
		# Never higher than the surface.
		var from := Vector2(foot.x, maxf(foot.y, minf(_size.y, 420.0)))
		for corner: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]:
			_points.append(from)
			_uvs.append(corner)
			_colors.append(look)
		_indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])

	func _draw() -> void:
		if not _indices.is_empty():
			RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(Vector2.ZERO, _size))
			RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices, _points, _colors, _uvs)

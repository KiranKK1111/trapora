class_name HeroMesh
extends RefCounted
## A picture made of rigid parts that follow bones and of soft strips that are bent anew every frame.
##
## Shapes, colours and triangles are prepared once. A frame only moves points, and everything is one draw call,
## so a detailed hero costs a phone hardly more than a simple one.

const OUTLINE_WIDTH: float = 1.15
## Where the light comes from. Every part has a soft shadow on the other side.
const SHADOW := Vector2(1.5, -1.9)
const GLEAM := Vector2(-0.8, 0.9)

var _parts: Array[PackedVector2Array] = []
## The bone of each part, or -1 - n for strip n.
var _bones := PackedInt32Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()
var _count: int = 0
var _strips: Array[PackedVector2Array] = []
var _points := PackedVector2Array()


## The colour of the line around a part: a deep tone of its own colour looks softer than black.
static func ink(color: Color) -> Color:
	return Color(color.darkened(0.64).lerp(Color("35204d"), 0.42), 1.0)


## The colour of a part where the light does not reach.
static func dim(color: Color, amount: float = 1.0) -> Color:
	return color.lerp(Color(color.r * 0.72, color.g * 0.64, color.b * 0.82, color.a), amount)


## An arm or leg along the y axis, with its radius at the start, the middle and the end.
static func limb(length: float, start: float, middle: float, end: float) -> PackedVector2Array:
	var shape := PackedVector2Array()
	for index: int in 7:
		shape.append(Vector2.from_angle(PI + PI * index / 6.0) * start)
	for share: float in [0.25, 0.5, 0.75]:
		shape.append(Vector2(_bulge(start, middle, end, share), length * share))
	for index: int in 7:
		shape.append(Vector2(0.0, length) + Vector2.from_angle(PI * index / 6.0) * end)
	for share: float in [0.75, 0.5, 0.25]:
		shape.append(Vector2(-_bulge(start, middle, end, share), length * share))
	return shape


## A closed smooth curve through a few points.
static func smooth(control: PackedVector2Array, steps: int = 4) -> PackedVector2Array:
	var shape := PackedVector2Array()
	var size: int = control.size()
	for index: int in size:
		for step: int in steps:
			shape.append(control[index].cubic_interpolate(control[(index + 1) % size], control[(index + size - 1) % size],
					control[(index + 2) % size], float(step) / steps))
	return shape


static func arc(center: Vector2, radii: Vector2, from: float, to: float, points: int) -> PackedVector2Array:
	var line := PackedVector2Array()
	for index: int in points:
		line.append(center + Vector2.from_angle(lerpf(from, to, float(index) / (points - 1))) * radii)
	return line


## A strand of hair: wide at the root, a full belly, and a fine tip.
static func lock(from: Vector2, control: Vector2, to: Vector2, root: float, belly: float, steps: int = 8) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in steps + 1:
		var share: float = float(index) / steps
		var at: Vector2 = from.lerp(control, share).lerp(control.lerp(to, share), share)
		if index == steps:
			left.append(at)
			break
		var along: Vector2 = (control - from).lerp(to - control, share).normalized()
		var half: float = 0.5 * (root * (1.0 - share) + belly * sin(share * PI))
		left.append(at + along.orthogonal() * half)
		right.append(at - along.orthogonal() * half)
	right.reverse()
	left.append_array(right)
	return left


## A part with a line around it, a shadow and a gleam.
func add(bone: int, shape: PackedVector2Array, color: Color, outline: float = OUTLINE_WIDTH) -> void:
	add_edge(bone, shape, color, outline)
	add_shaded(bone, shape, color)


func add_shaded(bone: int, shape: PackedVector2Array, color: Color, depth: float = 1.0) -> void:
	add_plain(bone, shape, color.lightened(0.07), color.darkened(0.05))
	add_crescent(bone, shape, SHADOW * depth, dim(color, 0.72))
	add_crescent(bone, shape, GLEAM * depth, Color(color.lightened(0.42), 0.7))


## The rim of a shape that a moved copy of it does not cover.
func add_crescent(bone: int, shape: PackedVector2Array, by: Vector2, color: Color) -> void:
	for rim: PackedVector2Array in Geometry2D.clip_polygons(shape, Transform2D(0.0, by) * shape):
		if not Geometry2D.is_polygon_clockwise(rim):
			_try_plain(bone, rim, color)


## Fills only what lies within another shape, such as the shadow of hair on a face.
func add_within(bone: int, shape: PackedVector2Array, within: PackedVector2Array, color: Color) -> void:
	for piece: PackedVector2Array in Geometry2D.intersect_polygons(shape, within):
		_try_plain(bone, piece, color)


## Several shapes that grow together, such as hair: one line around all of them, and one light over all of them.
func add_mass(bone: int, shapes: Array[PackedVector2Array], color: Color, outline: float = OUTLINE_WIDTH) -> void:
	var from: float = INF
	var to: float = -INF
	for shape: PackedVector2Array in shapes:
		add_edge(bone, shape, color, outline)
		for point: Vector2 in shape:
			from = minf(from, point.y)
			to = maxf(to, point.y)
	for shape: PackedVector2Array in shapes:
		_fill(bone, shape, color.lightened(0.12), dim(color, 0.42), from, to)


func add_edge(bone: int, shape: PackedVector2Array, color: Color, width: float = OUTLINE_WIDTH) -> void:
	var line: Color = ink(color)
	for grown: PackedVector2Array in Geometry2D.offset_polygon(shape, width, Geometry2D.JOIN_ROUND):
		if not Geometry2D.is_polygon_clockwise(grown):
			_try_plain(bone, grown, line)


func add_plain(bone: int, shape: PackedVector2Array, top: Color, bottom: Color) -> void:
	var from: float = INF
	var to: float = -INF
	for point: Vector2 in shape:
		from = minf(from, point.y)
		to = maxf(to, point.y)
	_fill(bone, shape, top, bottom, from, to)


## A very thin shape, which may be too thin to have an area.
func add_sliver(bone: int, shape: PackedVector2Array, color: Color) -> void:
	_try_plain(bone, shape, color)


## Reserves a strip of [param columns] points side by side, with a colour for every point. Returns its number for [method bend].
func add_strip(columns: int, colors: PackedColorArray) -> int:
	var triangles := PackedInt32Array()
	@warning_ignore("integer_division")
	var nodes: int = colors.size() / columns
	for node: int in range(1, nodes):
		for column: int in range(1, columns):
			var at: int = node * columns + column
			triangles.append_array([at - columns - 1, at - columns, at - 1, at - columns, at, at - 1])
	var shape := PackedVector2Array()
	shape.resize(colors.size())
	_strips.append(shape)
	_append(-_strips.size(), shape, colors, triangles)
	return _strips.size() - 1


func bend(strip: int, points: PackedVector2Array) -> void:
	_strips[strip] = points


func pose(bones: Array[Transform2D]) -> void:
	_points.clear()
	for index: int in _parts.size():
		var bone: int = _bones[index]
		if bone >= 0:
			_points.append_array(bones[bone] * _parts[index])
		else:
			_points.append_array(_strips[-bone - 1])


func draw_on(canvas: CanvasItem) -> void:
	if _points.size() == _count and _count > 0:
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices, _points, _colors)


func get_point_count() -> int:
	return _count


static func _bulge(start: float, middle: float, end: float, share: float) -> float:
	return lerpf(start, middle, share * 2.0) if share < 0.5 else lerpf(middle, end, share * 2.0 - 1.0)


## A tightly bent strand can cross itself. Growing it by a hair's breadth sorts that out.
func _fill(bone: int, shape: PackedVector2Array, top: Color, bottom: Color, from: float, to: float) -> void:
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(shape)
	if not triangles.is_empty():
		_append(bone, shape, OrganicShape.vertical_gradient(shape, top, bottom, from, to), triangles)
		return
	for piece: PackedVector2Array in Geometry2D.offset_polygon(shape, 0.03, Geometry2D.JOIN_ROUND):
		var clean: PackedInt32Array = Geometry2D.triangulate_polygon(piece)
		if not clean.is_empty() and not Geometry2D.is_polygon_clockwise(piece):
			_append(bone, piece, OrganicShape.vertical_gradient(piece, top, bottom, from, to), clean)


## Cutting shapes can leave slivers that have no area. Nobody misses them.
func _try_plain(bone: int, shape: PackedVector2Array, color: Color) -> void:
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(shape)
	if triangles.is_empty():
		return
	var colors := PackedColorArray()
	colors.resize(shape.size())
	colors.fill(color)
	_append(bone, shape, colors, triangles)


func _append(bone: int, shape: PackedVector2Array, colors: PackedColorArray, triangles: PackedInt32Array) -> void:
	assert(not triangles.is_empty(), "A part of a hero crosses itself")
	for index: int in triangles:
		_indices.append(_count + index)
	_parts.append(shape)
	_bones.append(bone)
	_colors.append_array(colors)
	_count += shape.size()

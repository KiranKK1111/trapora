class_name PolygonBatch
extends RefCounted
## Collects many shapes and draws them in one call. Phones handle that far better than single shapes.
## Later shapes cover earlier ones, as with normal drawing.

## Applied to everything added from now on.
var transform := Transform2D.IDENTITY

var _points := PackedVector2Array()
var _colors := PackedColorArray()
var _uvs := PackedVector2Array()
var _indices := PackedInt32Array()


## Adds a convex shape. [param uv] is stored for every point. Shaders can use it, for example as bending weight.
func add(shape: PackedVector2Array, color: Color, uv: Vector2 = Vector2.ZERO) -> void:
	var first: int = _points.size()
	for index: int in shape.size():
		_add_point(shape[index], color, uv)
		if index >= 2:
			_indices.append(first)
			_indices.append(first + index - 1)
			_indices.append(first + index)


## Adds a shape of any form with one colour per point.
func add_shape(shape: PackedVector2Array, colors: PackedColorArray) -> void:
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(shape)
	if triangles.is_empty():
		push_error("A shape with %d points crosses itself and cannot be drawn" % shape.size())
		return
	var first: int = _points.size()
	for index: int in shape.size():
		_add_point(shape[index], colors[index], Vector2.ZERO)
	for index: int in triangles:
		_indices.append(first + index)


func add_blade(x: float, lean: float, height: float, width: float, color: Color, bend: float) -> void:
	add(PackedVector2Array([Vector2(x - width * 0.5, 0.0), Vector2(x + lean, -height), Vector2(x + width * 0.5, 0.0)]), color)
	_uvs[_uvs.size() - 2] = Vector2(0.0, bend)


func add_line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	var side: Vector2 = (to - from).normalized().orthogonal() * width * 0.5
	add(PackedVector2Array([from + side, to + side, to - side, from - side]), color)


func add_polyline(points: PackedVector2Array, color: Color, width: float) -> void:
	for index: int in range(1, points.size()):
		add_line(points[index - 1], points[index], color, width)


func draw_on(canvas: CanvasItem) -> void:
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _indices, _points, _colors, _uvs)


func _add_point(point: Vector2, color: Color, uv: Vector2) -> void:
	_points.append(transform * point)
	_colors.append(color)
	_uvs.append(uv)

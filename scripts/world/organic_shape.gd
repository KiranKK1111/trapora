class_name OrganicShape
extends RefCounted
## Builds the irregular outlines the scenery is drawn from. The same generator state gives the same shape.

## Unit circles by their number of points. Almost everything is made of ellipses, so they have to be cheap.
static var _circles: Dictionary[int, PackedVector2Array] = {}


static func ellipse(center: Vector2, radii: Vector2, rotation: float = 0.0, points: int = 28) -> PackedVector2Array:
	if not _circles.has(points):
		var fresh := PackedVector2Array()
		for index: int in points:
			fresh.append(Vector2.from_angle(TAU * index / points))
		_circles[points] = fresh
	return Transform2D(rotation, radii, 0.0, center) * _circles[points]


## An outline between two x positions whose height varies smoothly within the given range.
static func wavy_line(rng: RandomNumberGenerator, from_x: float, to_x: float, min_y: float, max_y: float,
		spacing: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	var count: int = maxi(roundi((to_x - from_x) / spacing), 1)
	var previous: float = rng.randf_range(min_y, max_y)
	line.append(Vector2(from_x, previous))
	for index: int in count:
		var next: float = rng.randf_range(min_y, max_y)
		for step: int in range(1, 5):
			var weight: float = step / 4.0
			line.append(Vector2(lerpf(from_x, to_x, (index + weight) / count), lerpf(previous, next, smoothstep(0.0, 1.0, weight))))
		previous = next
	return line


## A curved strip that narrows from start to end, for trunks, branches, roots and thorns.
static func tapered(start: Vector2, bend: Vector2, end: Vector2, start_width: float, end_width: float,
		points: int = 10) -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for index: int in points + 1:
		var t: float = float(index) / points
		var center: Vector2 = start.lerp(bend, t).lerp(bend.lerp(end, t), t)
		var direction: Vector2 = (bend - start).lerp(end - bend, t).normalized()
		var half: Vector2 = direction.orthogonal() * lerpf(start_width, end_width, t) * 0.5
		left.append(center + half)
		right.append(center - half)
	right.reverse()
	left.append_array(right)
	return left


## One colour per point, blended from top to bottom.
static func vertical_gradient(outline: PackedVector2Array, top: Color, bottom: Color, top_y: float, bottom_y: float) -> PackedColorArray:
	var colors := PackedColorArray()
	for point: Vector2 in outline:
		colors.append(top.lerp(bottom, clampf(inverse_lerp(top_y, bottom_y, point.y), 0.0, 1.0)))
	return colors

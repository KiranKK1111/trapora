class_name FloaterLayer
extends SceneryLayer
## Things that hang in the air or in the water.

enum Kind { BALLOONS, JELLYFISH, LANTERNS, KITES, FISH }

@export var kind: Kind
@export var highest: float = 140.0
@export var lowest: float = 520.0
@export var size: float = 90.0
@export var spacing: float = 420.0
@export var second: Color


func _draw_scenery() -> void:
	var x: float = _rng.randf_range(0.0, spacing * 0.4)
	var index: int = 0
	while x < WIDTH - spacing * 0.2:
		var at := Vector2(x, _rng.randf_range(highest, lowest))
		var big: float = size * _rng.randf_range(0.6, 1.1)
		var tint: Color = [color, second, color.lerp(second, 0.5)][index % 3]
		match kind:
			Kind.BALLOONS:
				_draw_balloon(at, big, tint)
			Kind.JELLYFISH:
				_draw_jellyfish(at, big, tint)
			Kind.LANTERNS:
				_draw_lantern(at, big, tint)
			Kind.KITES:
				_draw_kite(at, big, tint)
			Kind.FISH:
				_draw_fish(at, big, tint)
		index += 1
		x += spacing * _rng.randf_range(0.6, 1.3)


func _draw_balloon(at: Vector2, radius: float, tint: Color) -> void:
	var skin := PackedVector2Array()
	for step: int in 17:
		skin.append(at + Vector2.from_angle(PI * 0.86 + PI * 1.28 * step / 16.0) * radius)
	skin.append(at + Vector2(radius * 0.2, radius * 1.25))
	skin.append(at + Vector2(-radius * 0.2, radius * 1.25))
	_batch.add_shape(skin, OrganicShape.vertical_gradient(skin, tint.lightened(0.15), tint.darkened(0.25), at.y - radius, at.y + radius * 1.2))
	for stripe: float in [-0.52, 0.0, 0.52]:
		_batch.add(OrganicShape.ellipse(at + Vector2(stripe * radius, radius * 0.02), Vector2(radius * 0.13, radius * (0.96 - absf(stripe) * 0.42)), stripe * 0.12, 20), Color(haze, 0.75))
	_batch.add(OrganicShape.ellipse(at + Vector2(-0.4, -0.5) * radius, Vector2(0.18, 0.3) * radius, 0.6, 14), Color(1.0, 1.0, 1.0, 0.35))
	for side: float in [-1.0, 1.0]:
		_batch.add_line(at + Vector2(side * radius * 0.19, radius * 1.24), at + Vector2(side * radius * 0.16, radius * 1.6), tint.darkened(0.5), 2.5)
	var basket := at + Vector2(0.0, radius * 1.72)
	_batch.add([basket + Vector2(-0.2, -0.13) * radius, basket + Vector2(0.2, -0.13) * radius, basket + Vector2(0.16, 0.13) * radius, basket + Vector2(-0.16, 0.13) * radius], Color("8a5a3c"))


func _draw_jellyfish(at: Vector2, radius: float, tint: Color) -> void:
	_batch.add(OrganicShape.ellipse(at, Vector2.ONE * radius * 1.7, 0.0, 24), Color(tint, 0.08))
	for index: int in 5:
		var root: Vector2 = at + Vector2((index - 2) * radius * 0.3, radius * 0.1)
		var line := PackedVector2Array()
		for step: int in 9:
			line.append(root + Vector2(sin(step * 0.9 + index) * radius * 0.12, step * radius * 0.2))
		for step: int in range(1, line.size()):
			_batch.add_line(line[step - 1], line[step], Color(tint.lightened(0.3), 0.6 - step * 0.06), radius * 0.07)
	var bell: PackedVector2Array = half_circle.duplicate()
	for index: int in bell.size():
		bell[index] = at + bell[index] * Vector2(radius * 0.85, radius)
	_batch.add_shape(bell, OrganicShape.vertical_gradient(bell, Color(tint.lightened(0.4), 0.95), Color(tint, 0.55), at.y - radius, at.y))
	for index: int in 5:
		_batch.add(OrganicShape.ellipse(at + Vector2((index - 2) * radius * 0.34, 0.0), Vector2(radius * 0.18, radius * 0.12), 0.0, 12), Color(tint.lightened(0.25), 0.85))


func _draw_lantern(at: Vector2, radius: float, tint: Color) -> void:
	for ring: int in 3:
		_batch.add(OrganicShape.ellipse(at, Vector2.ONE * radius * (1.9 - ring * 0.35), 0.0, 22), Color(tint, 0.07))
	var paper := PackedVector2Array([at + Vector2(-0.36, -0.62) * radius, at + Vector2(0.36, -0.62) * radius, at + Vector2(0.52, 0.1) * radius, at + Vector2(0.3, 0.62) * radius,
			at + Vector2(-0.3, 0.62) * radius, at + Vector2(-0.52, 0.1) * radius])
	_batch.add_shape(paper, OrganicShape.vertical_gradient(paper, tint.darkened(0.12), tint.lightened(0.55), at.y - radius * 0.6, at.y + radius * 0.6))
	for y: float in [-0.62, 0.62]:
		_batch.add_line(at + Vector2(-0.34, y) * radius, at + Vector2(0.34, y) * radius, tint.darkened(0.45), radius * 0.1)
	_batch.add_line(at + Vector2(0.0, 0.66) * radius, at + Vector2(0.0, 1.05) * radius, tint, radius * 0.06)


func _draw_kite(at: Vector2, radius: float, tint: Color) -> void:
	var turn: float = _rng.randf_range(-0.4, 0.4)
	var way := Vector2.from_angle(turn - PI * 0.5)
	var side: Vector2 = way.orthogonal()
	_batch.add([at + way * radius, at + side * radius * 0.6, at - way * radius], tint)
	_batch.add([at + way * radius, at - way * radius, at - side * radius * 0.6], tint.lightened(0.25))
	var last: Vector2 = at - way * radius
	for step: int in 9:
		var next: Vector2 = last - way * radius * 0.26 + side * sin(step * 1.1) * radius * 0.16
		_batch.add_line(last, next, Color(haze, 0.9), 3.0)
		if step % 2 == 1:
			_batch.add(OrganicShape.ellipse(next, Vector2(radius * 0.13, radius * 0.06), step, 8), second)
		last = next


func _draw_fish(at: Vector2, radius: float, tint: Color) -> void:
	for index: int in 5:
		var center: Vector2 = at + Vector2(_rng.randf_range(-1.6, 1.6), _rng.randf_range(-0.9, 0.9)) * radius
		var long: float = radius * _rng.randf_range(0.26, 0.42)
		_batch.add([center + Vector2(-long * 0.7, 0.0), center + Vector2(-long * 1.55, -long * 0.5), center + Vector2(-long * 1.55, long * 0.5)], tint.darkened(0.15))
		_batch.add(OrganicShape.ellipse(center, Vector2(long, long * 0.52), 0.0, 18), tint)
		_batch.add(OrganicShape.ellipse(center + Vector2(-long * 0.05, 0.0), Vector2(long * 0.16, long * 0.46), 0.15, 12), Color(second, 0.9))
		_batch.add(OrganicShape.ellipse(center + Vector2(long * 0.58, -long * 0.1), Vector2.ONE * long * 0.09, 0.0, 8), Color(0.1, 0.1, 0.2))


## The upper half of a unit circle.
static var half_circle: PackedVector2Array = _create_half_circle()


static func _create_half_circle() -> PackedVector2Array:
	var line := PackedVector2Array()
	for step: int in 19:
		line.append(Vector2.from_angle(PI + PI * step / 18.0))
	return line

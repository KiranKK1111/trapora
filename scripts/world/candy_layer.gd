class_name CandyLayer
extends SceneryLayer
## Rolling hills of ice cream, or a forest of giant sweets.

enum Kind { HILLS, SWEETS }

@export var kind: Kind
@export var top_y: float = 560.0
@export var tallest: float = 460.0
@export var frosting: Color
@export var stripe: Color


func _draw_scenery() -> void:
	if kind == Kind.HILLS:
		_draw_hills()
	else:
		_draw_sweets()
	_draw_base()


func _draw_hills() -> void:
	var x: float = 0.0
	while x < WIDTH:
		var half: float = _rng.randf_range(230.0, 390.0)
		var top: float = top_y + _rng.randf_range(0.0, 130.0)
		var hill: PackedVector2Array = OrganicShape.ellipse(Vector2(x, 900.0), Vector2(half, 900.0 - top), 0.0, 44)
		_batch.add_shape(hill, OrganicShape.vertical_gradient(hill, color, haze, top, HAZE_FULL_Y))
		# Frosting runs down from the top.
		var cap := PackedVector2Array()
		for step: int in 21:
			var angle: float = lerpf(-PI * 0.82, -PI * 0.18, step / 20.0)
			cap.append(Vector2(x, 900.0) + Vector2.from_angle(angle) * Vector2(half * 1.02, 906.0 - top))
		for step: int in 21:
			var share: float = 1.0 - step / 20.0
			var angle: float = lerpf(-PI * 0.82, -PI * 0.18, share)
			var at: Vector2 = Vector2(x, 900.0) + Vector2.from_angle(angle) * Vector2(half * 1.02, 906.0 - top)
			cap.append(at + Vector2(0.0, 5.0 + sin(share * PI) * (54.0 + 26.0 * sin(share * 30.0 + x))))
		_draw_flat(cap, frosting)
		for dot: int in 16:
			var angle: float = _rng.randf_range(-PI * 0.75, -PI * 0.25)
			var at: Vector2 = Vector2(x, 900.0) + Vector2.from_angle(angle) * Vector2(half, 900.0 - top) * _rng.randf_range(0.9, 0.965)
			_batch.add(OrganicShape.ellipse(at, Vector2(9.0, 3.6), _rng.randf_range(0.0, PI), 8), stripe if dot % 2 == 0 else color.darkened(0.12))
		x += half * _rng.randf_range(0.8, 1.2)


func _draw_sweets() -> void:
	var x: float = 90.0
	while x < WIDTH - 60.0:
		var tall: float = tallest * _rng.randf_range(0.5, 1.0)
		if _rng.randf() < 0.65:
			_draw_lollipop(x, tall)
		else:
			_draw_cane(x, tall * 0.85)
		x += _rng.randf_range(170.0, 400.0)


func _draw_lollipop(x: float, tall: float) -> void:
	var center := Vector2(x, 900.0 - tall)
	var radius: float = tall * 0.24
	_batch.add_line(Vector2(x, 900.0), center, haze, tall * 0.045)
	_batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * 1.07, 0.0, 40), color.darkened(0.16))
	_batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius, 0.0, 40), color)
	# A spiral, thinner towards the middle.
	var spiral := PackedVector2Array()
	for step: int in 53:
		var share: float = step / 52.0
		spiral.append(center + Vector2.from_angle(share * TAU * 2.4) * radius * 0.93 * (1.0 - share))
	for step: int in range(1, spiral.size()):
		_batch.add_line(spiral[step - 1], spiral[step], frosting, radius * 0.17 * (1.05 - float(step) / spiral.size()))
	_batch.add(OrganicShape.ellipse(center + Vector2(-0.4, -0.45) * radius, Vector2(0.26, 0.13) * radius, -0.7, 16), Color(1.0, 1.0, 1.0, 0.5))


func _draw_cane(x: float, tall: float) -> void:
	var width: float = tall * 0.085
	var side: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var bow: float = tall * 0.17
	var path := PackedVector2Array([Vector2(x, 900.0)])
	for step: int in range(1, 15):
		path.append(Vector2(x, 900.0 - tall * step / 14.0))
	for step: int in range(1, 15):
		var angle: float = PI * 1.08 * step / 14.0
		path.append(Vector2(x + side * bow * (1.0 - cos(angle)), 900.0 - tall - sin(angle) * bow))
	for step: int in range(1, path.size()):
		_batch.add_line(path[step - 1], path[step], stripe if step % 2 == 0 else frosting, width)

class_name ClockworkLayer
extends SceneryLayer
## A city of towers, chimneys and clocks, or machinery with wheels that really turn.

enum Kind { CITY, MACHINE }

@export var kind: Kind
@export var tallest: float = 460.0
@export var window: Color


func _ready() -> void:
	if kind == Kind.MACHINE:
		var rng := RandomNumberGenerator.new()
		rng.seed = layer_seed
		var x: float = 200.0
		while x < WIDTH - 200.0:
			var radius: float = rng.randf_range(80.0, 190.0)
			var at := Vector2(x, 820.0 - rng.randf_range(0.0, 280.0))
			_add_wheel(at, radius, 1.0)
			# The neighbour is driven by the first one, so it turns the other way.
			_add_wheel(at + Vector2.from_angle(rng.randf_range(-1.0, 0.1)) * radius * 1.72, radius * 0.55, -1.0 / 0.55)
			x += rng.randf_range(520.0, 880.0)


func _draw_scenery() -> void:
	if kind == Kind.CITY:
		var x: float = 0.0
		while x < WIDTH - 120.0:
			var width: float = _rng.randf_range(110.0, 220.0)
			_draw_tower(x, width, tallest * _rng.randf_range(0.4, 1.0))
			x += width * _rng.randf_range(0.8, 1.25)
	else:
		var x: float = 0.0
		while x < WIDTH:
			var y: float = _rng.randf_range(560.0, 760.0)
			_draw_gradient(PackedVector2Array([Vector2(x, y), Vector2(x + 54.0, y), Vector2(x + 54.0, 900.0), Vector2(x, 900.0)]), y)
			for ring: int in 3:
				_draw_flat(PackedVector2Array([Vector2(x - 9.0, y + ring * 105.0), Vector2(x + 63.0, y + ring * 105.0), Vector2(x + 63.0, y + 22.0 + ring * 105.0), Vector2(x - 9.0, y + 22.0 + ring * 105.0)]), color.lightened(0.08))
			x += _rng.randf_range(280.0, 620.0)
	_draw_base()


func _draw_tower(x: float, width: float, tall: float) -> void:
	var top: float = 900.0 - tall
	var right: float = x + width
	_draw_gradient(PackedVector2Array([Vector2(x, top), Vector2(right, top), Vector2(right, 900.0), Vector2(x, 900.0)]), top)
	_draw_flat(PackedVector2Array([Vector2(x - 10.0, top - 12.0), Vector2(right + 10.0, top - 12.0), Vector2(right + 10.0, top + 8.0), Vector2(x - 10.0, top + 8.0)]), color.lightened(0.1))
	var middle: float = x + width * 0.5
	match _rng.randi_range(0, 2):
		0:
			_draw_flat(PackedVector2Array([Vector2(x, top - 10.0), Vector2(middle, top - width * 0.85), Vector2(right, top - 10.0)]), color)
			_batch.add_line(Vector2(middle, top - width * 0.8), Vector2(middle, top - width * 1.2), color, 5.0)
		1:
			_batch.add(OrganicShape.ellipse(Vector2(middle, top - 8.0), Vector2(width * 0.46, width * 0.42), 0.0, 30), color)
		2:
			for stack: float in [0.25, 0.7]:
				_draw_flat(PackedVector2Array([Vector2(x + width * stack - 13.0, top - 74.0), Vector2(x + width * stack + 13.0, top - 74.0), Vector2(x + width * stack + 16.0, top), Vector2(x + width * stack - 16.0, top)]), color)
	if width > 160.0:
		var clock := Vector2(middle, top + width * 0.42)
		_batch.add(OrganicShape.ellipse(clock, Vector2.ONE * width * 0.27, 0.0, 30), color.darkened(0.2))
		_batch.add(OrganicShape.ellipse(clock, Vector2.ONE * width * 0.23, 0.0, 30), window)
		_batch.add_line(clock, clock + Vector2(0.0, -width * 0.17), color.darkened(0.3), 5.0)
		_batch.add_line(clock, clock + Vector2.from_angle(_rng.randf_range(0.0, TAU)) * width * 0.12, color.darkened(0.3), 6.0)
	var row: float = top + (width * 0.85 if width > 160.0 else 38.0)
	while row < 840.0:
		for column: int in 3:
			if _rng.randf() < 0.5:
				var at := Vector2(x + width * (0.22 + column * 0.28), row)
				_batch.add(PackedVector2Array([at + Vector2(-8.0, -13.0), at + Vector2(8.0, -13.0), at + Vector2(8.0, 13.0), at + Vector2(-8.0, 13.0)]), Color(window, _rng.randf_range(0.35, 0.95)))
		row += 58.0


func _add_wheel(at: Vector2, radius: float, speed: float) -> void:
	add_child(TurningWheel.new(at, radius, speed * 22.0 / radius, color.lerp(window, 0.12), haze))

class_name CosmicLayer
extends SceneryLayer
## Planets, drifting rocks with crystals, or a horizon of crystal spires.

enum Kind { PLANETS, ROCKS, SPIRES }

@export var kind: Kind
@export var glow: Color
@export var second: Color


func _draw_scenery() -> void:
	match kind:
		Kind.PLANETS:
			for index: int in 5:
				_draw_planet(Vector2(300.0 + index * 760.0, _rng.randf_range(170.0, 480.0)), _rng.randf_range(46.0, 150.0), index)
		Kind.ROCKS:
			var x: float = 120.0
			while x < WIDTH - 150.0:
				_draw_rock(Vector2(x, _rng.randf_range(250.0, 640.0)), _rng.randf_range(46.0, 120.0))
				x += _rng.randf_range(260.0, 560.0)
		Kind.SPIRES:
			var x: float = 0.0
			while x < WIDTH:
				_draw_cluster(x, _rng.randf_range(160.0, 420.0))
				x += _rng.randf_range(170.0, 420.0)
			_draw_base()


func _draw_planet(center: Vector2, radius: float, index: int) -> void:
	var bright: Color = glow if index % 2 == 0 else second
	for ring: int in 4:
		_batch.add(OrganicShape.ellipse(center, Vector2.ONE * radius * (1.5 - ring * 0.1), 0.0, 40), Color(bright, 0.045))
	var has_ring: bool = index % 2 == 0
	if has_ring:
		_draw_ring(center, radius, PI, bright)
	var ball: PackedVector2Array = OrganicShape.ellipse(center, Vector2.ONE * radius, 0.0, 52)
	_batch.add_shape(ball, OrganicShape.vertical_gradient(ball, bright.lerp(Color.WHITE, 0.2), color, center.y - radius, center.y + radius * 0.8))
	for band: int in 3:
		var y: float = (-0.45 + band * 0.4) * radius
		var half: float = sqrt(radius * radius - y * y) * 0.93
		_batch.add(OrganicShape.ellipse(center + Vector2(0.0, y), Vector2(half, radius * 0.075), 0.0, 26), Color(bright.lightened(0.35), 0.22))
	if has_ring:
		_draw_ring(center, radius, 0.0, bright)


## Half of the ring. The far half is drawn first, so the planet covers it.
func _draw_ring(center: Vector2, radius: float, from: float, bright: Color) -> void:
	for band: int in 2:
		var line := PackedVector2Array()
		for step: int in 27:
			var at: Vector2 = Vector2.from_angle(from + PI * step / 26.0) * Vector2(1.75 + band * 0.22, 0.4 + band * 0.05) * radius
			line.append(center + at.rotated(-0.28))
		_batch.add_polyline(line, Color(bright.lightened(0.45), 0.8 - band * 0.35), radius * (0.11 - band * 0.04))


func _draw_rock(center: Vector2, half: float) -> void:
	var rock := PackedVector2Array()
	for step: int in 14:
		rock.append(center + Vector2.from_angle(TAU * step / 14.0) * Vector2(half, half * 0.55) * _rng.randf_range(0.85, 1.08))
	_batch.add_shape(rock, OrganicShape.vertical_gradient(rock, haze, color, center.y - half * 0.5, center.y + half * 0.5))
	for crystal: int in 3:
		_draw_crystal(center + Vector2((crystal - 1) * half * 0.36, -half * 0.36), half * _rng.randf_range(0.5, 0.95), half * 0.15, (crystal - 1) * 0.3)


func _draw_cluster(x: float, tall: float) -> void:
	for index: int in [0, 4, 1, 3, 2]:
		_draw_crystal(Vector2(x + (index - 2) * tall * 0.13, 900.0), tall * (1.0 - absf(index - 2.0) * 0.2), tall * 0.085, (index - 2) * 0.2)


func _draw_crystal(foot: Vector2, tall: float, half: float, lean: float) -> void:
	var way := Vector2(sin(lean), -cos(lean))
	var side: Vector2 = way.orthogonal() * half
	var tip: Vector2 = foot + way * tall
	var shoulder: Vector2 = foot + way * tall * 0.78
	_batch.add_shape(PackedVector2Array([foot + side, shoulder + side, tip, foot]), PackedColorArray([haze, color.lerp(glow, 0.5), glow, haze]))
	_batch.add_shape(PackedVector2Array([foot, tip, shoulder - side, foot - side]), PackedColorArray([haze, glow.darkened(0.25), color, haze]))

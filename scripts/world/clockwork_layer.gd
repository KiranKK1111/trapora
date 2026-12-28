class_name ClockworkLayer
extends SceneryLayer
## A city of towers, chimneys and clocks, or machinery with wheels that really turn.

enum Kind { CITY, MACHINE }

const PIPE: float = 54.0

@export var kind: Kind
@export var tallest: float = 460.0
@export var window: Color


func _place_pictures() -> void:
	if kind == Kind.CITY:
		var pictures: SpriteBatch = _add_pictures(&"factories", {
			&"wood": color.lightened(0.24), &"leaf": color, &"accent": window, &"glow": 0.4, &"shade": Color(color.darkened(0.4), 0.55),
		}, 900.0 - tallest * 0.55)
		var x: float = 0.0
		while x < WIDTH - 60.0:
			var tall: float = tallest * _rng.randf_range(0.7, 1.25)
			pictures.add(_rng.randi_range(0, 2), Vector2(x, 906.0), tall, _flip(), 0.0, _rng.randf_range(0.9, 1.08))
			x += tall * _rng.randf_range(0.36, 0.52)
		return
	var paint: ShaderMaterial = SpriteBatch.create_paint({
		&"wood": color.lightened(0.12), &"leaf": color.lerp(window, 0.3), &"accent": window, &"haze": haze, &"haze_everywhere": 0.12,
		&"haze_from": 100000.0, &"haze_to": 200000.0, &"shade": Color(color.darkened(0.4), 0.6),
	})
	var at: float = 200.0
	while at < WIDTH - 200.0:
		var radius: float = _rng.randf_range(95.0, 200.0)
		var center := Vector2(at, 820.0 - _rng.randf_range(0.0, 280.0))
		_add_wheel(center, radius, 1.0, paint)
		# The neighbour is driven by the first one, so it turns the other way.
		_add_wheel(center + Vector2.from_angle(_rng.randf_range(-1.0, 0.1)) * radius * 1.5, radius * 0.55, -1.0 / 0.55, paint)
		at += _rng.randf_range(520.0, 880.0)


func _draw_scenery() -> void:
	if kind == Kind.MACHINE:
		var x: float = 0.0
		while x < WIDTH:
			var y: float = _rng.randf_range(560.0, 760.0)
			_draw_pipe(Rect2(x, y, PIPE, 900.0 - y), 0.0)
			for ring: int in 3:
				_draw_pipe(Rect2(x - 7.0, y + ring * 105.0, PIPE + 14.0, 20.0), 0.09)
			x += _rng.randf_range(280.0, 620.0)
	_draw_base()


## A round pipe: light runs down a little beside its middle.
func _draw_pipe(area: Rect2, lighter: float) -> void:
	var shades: Array[float] = [-0.45, 0.02, 0.24, 0.02, -0.5]
	var places: Array[float] = [0.0, 0.35, 0.62, 0.82, 1.0]
	for strip: int in 4:
		var points := PackedVector2Array()
		var colors := PackedColorArray()
		for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
			var at := Vector2(area.position.x + area.size.x * places[strip + corner.x], area.position.y + area.size.y * corner.y)
			var shade: float = shades[strip + corner.x] + lighter
			var tint: Color = color.lightened(shade) if shade > 0.0 else color.darkened(-shade)
			points.append(at)
			colors.append(tint.lerp(haze, smoothstep(560.0, HAZE_FULL_Y, at.y)))
		_batch.add_shaded(points, colors)


func _add_wheel(at: Vector2, radius: float, speed: float, paint: ShaderMaterial) -> void:
	var wheel := TurningWheel.new(at, radius, speed * 22.0 / radius, paint)
	wheel.show_behind_parent = true
	add_child(wheel)

class_name RidgeLayer
extends SceneryLayer
## Hills or mountains along the horizon.

@export var is_mountainous: bool = false
@export var top_y: float = 520.0
@export var height: float = 180.0
## Snow or glow on the peaks. Transparent for none.
@export var cap: Color = Color.TRANSPARENT


func _draw_scenery() -> void:
	if is_mountainous:
		_draw_mountains()
	else:
		_draw_hills()


func _draw_hills() -> void:
	var first: float = _rng.randf_range(0.0, TAU)
	var second: float = _rng.randf_range(0.0, TAU)
	var third: float = _rng.randf_range(0.0, TAU)
	var outline := PackedVector2Array([Vector2(WIDTH + 1.0, GROUND_Y), Vector2(-1.0, GROUND_Y)])
	for index: int in 121:
		# Whole waves per width, so the ends meet.
		var angle: float = TAU * index / 120.0
		var wave: float = 0.5 * sin(angle * 2.0 + first) + 0.32 * sin(angle * 5.0 + second) + 0.18 * sin(angle * 11.0 + third)
		outline.append(Vector2(WIDTH * index / 120.0, top_y + height * (0.5 - 0.5 * wave)))
	_draw_gradient(outline, top_y)


func _draw_mountains() -> void:
	var x: float = 0.0
	while x < WIDTH:
		var half: float = _rng.randf_range(210.0, 380.0)
		var peak := Vector2(x, top_y + _rng.randf_range(0.0, height))
		var base_y: float = top_y + height + 200.0
		var ridge := Vector2(peak.x + _rng.randf_range(-40.0, 40.0), base_y)
		_draw_gradient(PackedVector2Array([peak, Vector2(x + half, base_y), Vector2(x - half, base_y)]), peak.y)
		# The side away from the light.
		var shade: Color = Color(color.darkened(0.22), 0.55)
		_batch.add_shape(PackedVector2Array([peak, Vector2(x + half, base_y), ridge]), PackedColorArray([shade, Color(shade, 0.0), Color(shade, 0.0)]))
		if cap.a > 0.0:
			_draw_cap(peak, half, base_y)
		x += half * _rng.randf_range(0.75, 1.15)
	_draw_base(top_y + height + 150.0)


func _draw_cap(peak: Vector2, half: float, base_y: float) -> void:
	var share: float = _rng.randf_range(0.26, 0.38)
	var low: float = lerpf(peak.y, base_y, share)
	var edge := PackedVector2Array([peak])
	for index: int in 7:
		var across: float = 1.0 - index / 3.0
		var drip: float = 0.0 if index == 0 or index == 6 else (24.0 if index % 2 == 0 else -20.0)
		edge.append(Vector2(peak.x + half * share * across, low + drip))
	_draw_flat(edge, cap)

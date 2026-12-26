class_name SpireLayer
extends SceneryLayer
## Rock spires that grow from the ground and hang from above. Their cracks can glow.

@export var glow: Color = Color.TRANSPARENT
@export var tallest: float = 520.0
@export var spacing: float = 300.0
## Spires hanging from the ceiling, for caves.
@export var has_ceiling: bool = false


func _draw_scenery() -> void:
	var x: float = 0.0
	while x < WIDTH:
		var width: float = spacing * _rng.randf_range(0.35, 0.75)
		_draw_spire(x, 900.0, -tallest * _rng.randf_range(0.45, 1.0), width)
		if has_ceiling and _rng.randf() < 0.75:
			_draw_spire(x + spacing * 0.5, 0.0, tallest * _rng.randf_range(0.25, 0.6), width * 0.8)
		x += spacing * _rng.randf_range(0.7, 1.4)
	if has_ceiling:
		_draw_flat(PackedVector2Array([Vector2(0, ABOVE_SCREEN), Vector2(WIDTH, ABOVE_SCREEN), Vector2(WIDTH, 14), Vector2(0, 14)]), color)
	_draw_base()


## [param reach] is negative for spires that point up.
func _draw_spire(x: float, root_y: float, reach: float, width: float) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var drift: float = _rng.randf_range(-0.35, 0.35) * width
	for index: int in 7:
		var t: float = index / 6.0
		var half: float = width * 0.5 * pow(1.0 - t, 0.75) + 3.0
		var center: float = x + drift * t
		var y: float = root_y + reach * t
		left.append(Vector2(center - half + _rng.randf_range(-0.1, 0.1) * half, y))
		right.append(Vector2(center + half + _rng.randf_range(-0.1, 0.1) * half, y))
	var lit: PackedVector2Array = left.duplicate()
	right.reverse()
	left.append_array(right)
	_draw_gradient(left, 480.0)
	_batch.add_polyline(lit, Color(haze, 0.35), 4.0)
	if glow.a > 0.0:
		var crack := PackedVector2Array()
		for index: int in 6:
			var t: float = index / 6.0
			crack.append(Vector2(x + drift * t + _rng.randf_range(-0.16, 0.16) * width * (1.0 - t), root_y + reach * (0.04 + t * 0.7)))
		_batch.add_polyline(crack, Color(glow, glow.a * 0.25), 16.0)
		_batch.add_polyline(crack, glow, 4.0)

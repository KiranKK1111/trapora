class_name PineLayer
extends SceneryLayer
## Conifers, with snow on their branches if a cap colour is set.

@export var cap: Color = Color.TRANSPARENT
@export var tallest: float = 420.0
@export var spacing: float = 170.0


func _draw_scenery() -> void:
	var x: float = 0.0
	while x < WIDTH:
		_draw_pine(x, tallest * _rng.randf_range(0.6, 1.0))
		x += spacing * _rng.randf_range(0.55, 1.5)
	_draw_base()


func _draw_pine(x: float, height: float) -> void:
	var floor_y: float = 880.0
	var tiers: int = 5
	_draw_flat(PackedVector2Array([Vector2(x - height * 0.03, floor_y), Vector2(x, floor_y - height * 0.5), Vector2(x + height * 0.03, floor_y)]), color)
	for index: int in tiers:
		var share: float = float(index) / tiers
		var low: float = floor_y - height * (0.12 + share * 0.72)
		var top: float = low - height * 0.3
		var half: float = height * 0.24 * (1.0 - share * 0.72)
		var skirt := PackedVector2Array([Vector2(x, top), Vector2(x + half * 0.55, lerpf(top, low, 0.62)), Vector2(x + half, low + 8.0),
				Vector2(x + half * 0.4, low - 4.0), Vector2(x, low + 7.0), Vector2(x - half * 0.4, low - 4.0),
				Vector2(x - half, low + 8.0), Vector2(x - half * 0.55, lerpf(top, low, 0.62))])
		_draw_gradient(skirt, 640.0)
		if cap.a > 0.0:
			_draw_flat(PackedVector2Array([Vector2(x, top), Vector2(x + half * 0.5, lerpf(top, low, 0.6)), Vector2(x + half * 0.16, lerpf(top, low, 0.44)),
					Vector2(x - half * 0.1, lerpf(top, low, 0.62)), Vector2(x - half * 0.46, lerpf(top, low, 0.56))]), cap)

class_name SeaLayer
extends SceneryLayer
## The open sea up to the horizon, with light on its waves.

@export var top_y: float = 700.0
@export var glint: Color = Color.WHITE


func _draw_scenery() -> void:
	_batch.add_shape(PackedVector2Array([Vector2(0.0, top_y), Vector2(WIDTH, top_y), Vector2(WIDTH, BASE_Y), Vector2(0.0, BASE_Y)]), PackedColorArray([haze, haze, color, color]))
	_draw_flat(PackedVector2Array([Vector2(0.0, BASE_Y), Vector2(WIDTH, BASE_Y), Vector2(WIDTH, GROUND_Y), Vector2(0.0, GROUND_Y)]), color)
	# Waves are thin and close together at the horizon, and wide and dark in front.
	for wave: int in 420:
		var near: float = pow(_rng.randf(), 1.6)
		var at := Vector2(_rng.randf_range(0.0, WIDTH), lerpf(top_y + 3.0, BASE_Y + 30.0, near))
		var half := Vector2(lerpf(16.0, 95.0, near) * _rng.randf_range(0.6, 1.3), lerpf(0.9, 4.6, near))
		var is_bright: bool = _rng.randf() < 0.55
		_batch.add(OrganicShape.ellipse(at, half, 0.0, 12), Color(glint, lerpf(0.75, 0.28, near)) if is_bright else Color(color.darkened(0.3), 0.28))

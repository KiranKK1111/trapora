class_name CloudLayer
extends SceneryLayer
## Heaped clouds at different heights.

@export var highest: float = 120.0
@export var lowest: float = 460.0
@export var size: float = 120.0
@export var spacing: float = 520.0


func _draw_scenery() -> void:
	var x: float = 0.0
	while x < WIDTH - spacing * 0.4:
		_draw_cloud(Vector2(x, _rng.randf_range(highest, lowest)), size * _rng.randf_range(0.55, 1.1))
		x += spacing * _rng.randf_range(0.6, 1.4)


func _draw_cloud(center: Vector2, radius: float) -> void:
	var puffs: int = _rng.randi_range(4, 6)
	var shapes: Array[PackedVector2Array] = []
	for index: int in puffs:
		var along: float = index - (puffs - 1) * 0.5
		var bulk: float = radius * (1.0 - 0.13 * along * along) * _rng.randf_range(0.6, 0.8)
		shapes.append(OrganicShape.ellipse(center + Vector2(along * radius * 0.62, -bulk * 0.4), Vector2(bulk, bulk * 0.8), 0.0, 32))
	for shape: PackedVector2Array in shapes:
		_batch.add_shape(shape, OrganicShape.vertical_gradient(shape, color, haze, center.y - radius * 0.8, center.y + radius * 0.4))

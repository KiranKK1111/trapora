class_name IslandLayer
extends SceneryLayer
## Islands floating in the sky, with a meadow and a tree on top.

@export var grass: Color
@export var highest: float = 240.0
@export var lowest: float = 600.0
@export var size: float = 220.0
@export var spacing: float = 640.0


func _draw_scenery() -> void:
	var x: float = 100.0
	while x < WIDTH - 200.0:
		_draw_island(Vector2(x, _rng.randf_range(highest, lowest)), size * _rng.randf_range(0.5, 1.0))
		x += spacing * _rng.randf_range(0.7, 1.4)


func _draw_island(top: Vector2, half: float) -> void:
	var rock := PackedVector2Array([top + Vector2(-half, 0.0), top + Vector2(half, 0.0)])
	for index: int in range(1, 8):
		var t: float = index / 8.0
		rock.append(top + Vector2(lerpf(half, -half, t), sin(PI * t) * half * _rng.randf_range(0.65, 1.0)))
	_batch.add_shape(rock, OrganicShape.vertical_gradient(rock, color, haze, top.y, top.y + half))
	var trunk: Vector2 = top + Vector2(half * _rng.randf_range(-0.4, 0.4), 0.0)
	_draw_flat(OrganicShape.tapered(trunk + Vector2(0.0, 4.0), trunk + Vector2(6.0, -half * 0.25), trunk + Vector2(0.0, -half * 0.5), half * 0.09, half * 0.05), color.darkened(0.2))
	for puff: Vector3 in [Vector3(-0.16, -0.5, 0.2), Vector3(0.16, -0.52, 0.2), Vector3(0.0, -0.68, 0.23)]:
		_batch.add(OrganicShape.ellipse(trunk + Vector2(puff.x, puff.y) * half, Vector2(puff.z, puff.z * 0.85) * half), grass.darkened(0.12 if puff.x != 0.0 else 0.0))
	_batch.add(OrganicShape.ellipse(top + Vector2(0.0, 2.0), Vector2(half * 1.03, half * 0.09), 0.0, 36), grass)

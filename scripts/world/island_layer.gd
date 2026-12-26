class_name IslandLayer
extends SceneryLayer
## Islands floating in the sky, with a meadow and trees on top.

@export var grass: Color
@export var highest: float = 240.0
@export var lowest: float = 600.0
@export var size: float = 220.0
@export var spacing: float = 640.0


func _place_pictures() -> void:
	var batch: SpriteBatch = _add_pictures(&"islands", {&"wood": color, &"leaf": grass, &"accent": grass, &"shade": Color(haze.darkened(0.35), 0.45)}, 5000.0)
	batch.material.set(&"shader_parameter/haze_to", 6000.0)
	var x: float = 100.0
	while x < WIDTH - 200.0:
		var tall: float = size * _rng.randf_range(1.3, 2.7)
		batch.add(_rng.randi_range(0, 1), Vector2(x, _rng.randf_range(highest, lowest) + tall * 0.5), tall, _flip(), 0.0, 1.0, lerpf(0.4, 0.0, clampf(tall / (size * 2.4), 0.0, 1.0)))
		x += spacing * _rng.randf_range(0.7, 1.4)

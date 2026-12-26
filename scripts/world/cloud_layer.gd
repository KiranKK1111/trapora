class_name CloudLayer
extends SceneryLayer
## Heaped clouds at different heights.

@export var highest: float = 120.0
@export var lowest: float = 460.0
@export var size: float = 120.0
@export var spacing: float = 520.0


func _place_pictures() -> void:
	var batch: SpriteBatch = _add_pictures(&"clouds", {&"wood": color, &"leaf": color, &"accent": color, &"shade": Color(haze.darkened(0.12), 0.9), &"light": 0.98}, 5000.0)
	batch.material.set(&"shader_parameter/haze_to", 6000.0)
	var x: float = 0.0
	while x < WIDTH - spacing * 0.4:
		var tall: float = size * _rng.randf_range(1.0, 2.1)
		var at := Vector2(x, _rng.randf_range(highest, lowest) + tall * 0.5)
		batch.add(_rng.randi_range(0, 2), at, tall, _flip(), 0.0, 1.0, 0.0, color.a)
		x += spacing * _rng.randf_range(0.6, 1.4)

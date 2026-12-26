class_name SpireLayer
extends SceneryLayer
## Rock spires that grow from the ground and hang from above. Their cracks can glow.

@export var glow: Color = Color.TRANSPARENT
@export var tallest: float = 520.0
@export var spacing: float = 300.0
## Spires hanging from the ceiling, for caves.
@export var has_ceiling: bool = false


func _place_pictures() -> void:
	var rock: Color = color.lightened(0.16)
	var batch: SpriteBatch = _add_pictures(&"spires", {&"wood": rock, &"leaf": rock.lerp(haze, 0.3), &"accent": Color(glow, 1.0) if glow.a > 0.0 else rock.darkened(0.3),
			&"glow": glow.a * 1.2}, 520.0)
	var x: float = 0.0
	while x < WIDTH:
		var tall: float = tallest * _rng.randf_range(0.5, 1.08)
		batch.add(_rng.randi_range(0, 2), Vector2(x, 900.0), tall, _flip())
		if has_ceiling and _rng.randf() < 0.8:
			_hang(batch, x + spacing * 0.5, tallest * _rng.randf_range(0.35, 0.72))
		x += spacing * _rng.randf_range(0.55, 1.15)


func _hang(batch: SpriteBatch, x: float, tall: float) -> void:
	var half: float = tall * SpriteBatch.get_shape(&"spires") * 0.5
	batch.add_corners(_rng.randi_range(0, 2), PackedVector2Array([Vector2(x - half, -20.0), Vector2(x + half, -20.0), Vector2(x + half, tall), Vector2(x - half, tall)]),
			PackedVector2Array([Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0)]), 0.0, 0.8, 0.0, 1.0)


func _draw_scenery() -> void:
	if has_ceiling:
		_draw_flat(PackedVector2Array([Vector2(0, ABOVE_SCREEN), Vector2(WIDTH, ABOVE_SCREEN), Vector2(WIDTH, 0), Vector2(0, 0)]), color.darkened(0.1))
	_draw_base()

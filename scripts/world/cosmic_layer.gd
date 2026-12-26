class_name CosmicLayer
extends SceneryLayer
## Planets, drifting rocks with crystals, or a horizon of crystal spires.

enum Kind { PLANETS, ROCKS, SPIRES }

@export var kind: Kind
@export var glow: Color
@export var second: Color


func _place_pictures() -> void:
	match kind:
		Kind.PLANETS:
			_place_planets()
		Kind.ROCKS:
			var batch: SpriteBatch = _add_pictures(&"asteroids", {&"wood": color.lightened(0.2), &"leaf": second, &"accent": glow, &"glow": 0.6}, 5000.0)
			batch.material.set(&"shader_parameter/haze_to", 6000.0)
			var x: float = 120.0
			while x < WIDTH - 150.0:
				batch.add(_rng.randi_range(0, 1), Vector2(x, _rng.randf_range(330.0, 720.0)), _rng.randf_range(90.0, 230.0), _flip())
				x += _rng.randf_range(260.0, 560.0)
		Kind.SPIRES:
			var batch: SpriteBatch = _add_pictures(&"crystals", {&"wood": color.lerp(glow, 0.45), &"leaf": second.lerp(color, 0.3), &"accent": glow.lightened(0.2), &"glow": 0.5}, 600.0)
			var x: float = 0.0
			while x < WIDTH:
				batch.add(_rng.randi_range(0, 2), Vector2(x, 900.0), _rng.randf_range(200.0, 470.0), _flip())
				x += _rng.randf_range(170.0, 420.0)


## Every planet has colours of its own, and they need two sheets for that.
func _place_planets() -> void:
	var paints: Array[Dictionary] = [
		{&"wood": glow.lerp(Color.WHITE, 0.15), &"leaf": second, &"accent": Color.WHITE, &"shade": Color(color, 0.6)},
		{&"wood": second.lerp(color, 0.25), &"leaf": glow.lerp(second, 0.5), &"accent": Color.WHITE, &"shade": Color(color, 0.6)},
	]
	var batches: Array[SpriteBatch] = []
	for paint: Dictionary in paints:
		var batch: SpriteBatch = _add_pictures(&"planets", Dictionary(paint, TYPE_STRING_NAME, &"", null, TYPE_NIL, &"", null), 5000.0)
		batch.material.set(&"shader_parameter/haze_to", 6000.0)
		batches.append(batch)
	for index: int in 5:
		batches[index % 2].add(_rng.randi_range(0, 2), Vector2(300.0 + index * 760.0, _rng.randf_range(330.0, 620.0)), _rng.randf_range(150.0, 400.0), _flip())


func _draw_scenery() -> void:
	if kind == Kind.SPIRES:
		_draw_base()

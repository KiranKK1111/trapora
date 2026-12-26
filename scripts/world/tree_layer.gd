class_name TreeLayer
extends SceneryLayer
## A forest in the distance.

enum Kind {
	TREELINE, ## A distant row of crowns.
	GROVE, ## Whole trees.
	TRUNKS, ## Huge near trunks that reach past the top of the screen.
}

const FOOT: float = 900.0

@export var kind: Kind
## The colour of the windows in hollow trees, and a little of the leaves.
@export var light := Color("ffb776")
## Colour of the leaves. Without one they take the colour of the layer.
@export var leaf: Color = Color.TRANSPARENT


func _place_pictures() -> void:
	var green: Color = leaf if leaf.a > 0.0 else color.lerp(light, 0.16).lightened(0.08)
	var paint: Dictionary[StringName, Variant] = {&"wood": color.lerp(Color("7a5a42"), 0.35), &"leaf": green, &"accent": light}
	match kind:
		Kind.TREELINE:
			var batch: SpriteBatch = _add_pictures(&"oaks", paint, 610.0)
			for row: int in 2:
				var x: float = 0.0
				while x < WIDTH:
					var tall: float = _rng.randf_range(230.0, 330.0)
					batch.add(_rng.randi_range(0, 2), Vector2(x, 800.0 + row * 40.0 + 26.0 * sin(x * TAU * 3.0 / WIDTH)), tall, _flip(), 0.04, 1.0, 0.3 - row * 0.3)
					x += tall * _rng.randf_range(0.3, 0.55)
		Kind.GROVE:
			var batch: SpriteBatch = _add_pictures(&"oaks", paint, 560.0)
			var x: float = 0.0
			while x < WIDTH:
				batch.add(_rng.randi_range(0, 2), Vector2(x, FOOT), _rng.randf_range(520.0, 740.0), _flip(), 0.14, _rng.randf_range(0.92, 1.08))
				x += _rng.randf_range(250.0, 430.0)
		Kind.TRUNKS:
			paint[&"leaf"] = green.lerp(Color("7f9a4a"), 0.3)
			var batch: SpriteBatch = _add_pictures(&"trunks", paint, 480.0)
			var x: float = _rng.randf_range(100.0, 300.0)
			while x < WIDTH - 200.0:
				batch.add(_rng.randi_range(0, 1), Vector2(x, FOOT + 20.0), _rng.randf_range(1850.0, 2150.0), _flip())
				x += _rng.randf_range(560.0, 1050.0)


func _draw_scenery() -> void:
	if kind == Kind.TREELINE:
		_batch.add_shape(PackedVector2Array([Vector2(0.0, 760.0), Vector2(WIDTH, 760.0), Vector2(WIDTH, GROUND_Y), Vector2(0.0, GROUND_Y)]),
				PackedColorArray([Color(haze, 0.0), Color(haze, 0.0), haze, haze]))
	else:
		_draw_base()

class_name PineLayer
extends SceneryLayer
## Conifers, with snow on their branches if a cap colour is set.

@export var cap: Color = Color.TRANSPARENT
@export var tallest: float = 420.0
@export var spacing: float = 170.0
## Colour of the needles. Without one they take the colour of the layer.
@export var leaf: Color = Color.TRANSPARENT


func _place_pictures() -> void:
	var needles: Color = leaf if leaf.a > 0.0 else color.lightened(0.12)
	var snow: Color = needles.lerp(Color(cap, 1.0), 0.35 + cap.a * 0.65) if cap.a > 0.0 else needles.lightened(0.12)
	var batch: SpriteBatch = _add_pictures(&"pines", {&"wood": color.lerp(Color("5a4032"), 0.4), &"leaf": needles, &"accent": snow}, 640.0)
	# Trees at the back are smaller and lost in the mist.
	for row: int in 2:
		var x: float = 0.0
		while x < WIDTH:
			var height: float = tallest * _rng.randf_range(0.7, 1.12) * (0.72 if row == 0 else 1.0)
			batch.add(_rng.randi_range(0, 2), Vector2(x, 885.0), height, _flip(), 0.12 * height / 400.0, 1.0, 0.38 if row == 0 else 0.0)
			x += spacing * _rng.randf_range(0.55, 1.5)


func _draw_scenery() -> void:
	_draw_base()

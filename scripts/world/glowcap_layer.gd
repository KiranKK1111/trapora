class_name GlowcapLayer
extends SceneryLayer
## Giant mushrooms that light up a cave.

@export var glow: Color = Color.TRANSPARENT
@export var tallest: float = 480.0
@export var spacing: float = 420.0


func _place_pictures() -> void:
	var cap: Color = color.lerp(Color(glow, 1.0), 0.5)
	var batch: SpriteBatch = _add_pictures(&"toadstools", {&"wood": color.lerp(Color("e8dcc8"), 0.35), &"leaf": cap, &"accent": Color(glow, 1.0),
			&"glow": glow.a * 0.9}, 620.0)
	var x: float = 0.0
	while x < WIDTH:
		var height: float = tallest * _rng.randf_range(0.55, 1.12)
		var cell: int = _rng.randi_range(0, 2)
		# A small one leans on the big one.
		batch.add(_rng.randi_range(0, 2), Vector2(x + height * _rng.randf_range(0.28, 0.42), 895.0), height * _rng.randf_range(0.35, 0.55), _flip(), 0.0, 0.85)
		batch.add(cell, Vector2(x, 895.0), height, _flip(), 0.0)
		x += spacing * _rng.randf_range(0.55, 1.35)


func _draw_scenery() -> void:
	_draw_base()

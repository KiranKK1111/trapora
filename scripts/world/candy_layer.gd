class_name CandyLayer
extends SceneryLayer
## Rolling hills of ice cream, or a forest of giant sweets.

enum Kind { HILLS, SWEETS }

@export var kind: Kind
@export var top_y: float = 560.0
@export var tallest: float = 460.0
@export var frosting: Color
@export var stripe: Color


func _place_pictures() -> void:
	var is_hills: bool = kind == Kind.HILLS
	var pictures: SpriteBatch = _add_pictures(&"candy_hill" if is_hills else &"sweets", {
		&"wood": color.lightened(0.08), &"leaf": stripe, &"accent": frosting.lerp(color, 0.32 if is_hills else 0.06), &"shade": Color(color.darkened(0.3), 0.6),
	}, top_y if is_hills else 900.0 - tallest * 0.5)
	if is_hills:
		var x: float = 0.0
		while x < WIDTH:
			var half: float = _rng.randf_range(260.0, 420.0)
			var top: float = top_y + _rng.randf_range(0.0, 130.0)
			pictures.add_rect(0, Rect2(x - half * 1.05, top, half * 2.1, 912.0 - top), _flip(), 0.0, _rng.randf_range(0.95, 1.05))
			x += half * _rng.randf_range(0.8, 1.2)
		return
	var at: float = 90.0
	while at < WIDTH - 60.0:
		var is_cane: bool = _rng.randf() > 0.65
		pictures.add(1 if is_cane else 0, Vector2(at, 906.0), tallest * _rng.randf_range(0.6, 1.2) * (0.85 if is_cane else 1.0), _flip())
		at += _rng.randf_range(170.0, 400.0)


func _draw_scenery() -> void:
	_draw_base()

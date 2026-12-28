class_name FloaterLayer
extends SceneryLayer
## Balloons, lanterns and kites that hang in the air.

enum Kind { BALLOONS = 0, LANTERNS = 2, KITES = 3 }

## The first of the two cells of a kind, and how tall its picture is in multiples of [member size].
const PICTURES: Dictionary[Kind, Array] = {Kind.BALLOONS: [0, 3.1], Kind.LANTERNS: [2, 1.75], Kind.KITES: [4, 2.7]}

@export var kind: Kind
@export var highest: float = 140.0
@export var lowest: float = 520.0
@export var size: float = 90.0
@export var spacing: float = 420.0
@export var second: Color

## Middle and radius of the light around every lantern.
var _lights: Array[Vector3] = []


func _place_pictures() -> void:
	var pictures: SpriteBatch = _add_pictures(&"floats", {
		&"wood": color.lightened(0.12), &"leaf": second.lightened(0.12), &"accent": Color("fff6e6"), &"haze": Color(haze, 0.0),
		&"glow": 0.7 if kind == Kind.LANTERNS else 0.0, &"shade": Color(color.darkened(0.5), 0.35),
	}, 0.0)
	var x: float = _rng.randf_range(0.0, spacing * 0.4)
	var index: int = _rng.randi_range(0, 1)
	while x < WIDTH - spacing * 0.2:
		var big: float = size * _rng.randf_range(0.6, 1.1)
		var at := Vector2(x, _rng.randf_range(highest, lowest))
		var tall: float = big * (PICTURES[kind][1] as float)
		pictures.add((PICTURES[kind][0] as int) + index % 2, at + Vector2(0.0, tall * 0.5), tall, kind != Kind.LANTERNS and _flip(), 0.02 if kind == Kind.KITES else 0.0)
		if kind == Kind.LANTERNS:
			_lights.append(Vector3(at.x, at.y + big * 0.15, big * 2.6))
		index += 1
		x += spacing * _rng.randf_range(0.6, 1.3)


func _draw() -> void:
	for light: Vector3 in _lights:
		draw_texture_rect(Sculpture.SOFT, Rect2(light.x - light.z, light.y - light.z, light.z * 2.0, light.z * 2.0), false, Color(color.lerp(second, 0.5), 0.34))

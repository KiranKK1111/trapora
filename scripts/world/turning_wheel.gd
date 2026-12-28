class_name TurningWheel
extends SpriteBatch
## A gear in the scenery. It is drawn once and only turned.

## The picture is a little larger than the gear.
const MARGIN: float = 1.04

var _speed: float


func _init(at: Vector2, radius: float, speed: float, paint: ShaderMaterial) -> void:
	super(&"gears")
	position = at
	material = paint
	_speed = speed
	add_rect(0 if radius > 110.0 else 1, Rect2(-Vector2.ONE * radius * MARGIN, Vector2.ONE * radius * 2.0 * MARGIN))


func _process(delta: float) -> void:
	rotation += _speed * delta

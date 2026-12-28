class_name FlyerView
extends FoeView
## A large moth.

const UNIT: float = 31.0
## Down and up again.
const BEAT: Array[int] = [0, 1, 2, 3, 4, 5, 4, 3, 2, 1]


func _ready() -> void:
	add_child(_create_glow(FlyerModel.SIZE * 0.5, 130.0, _theme.door_rim, 0.22))


func _draw() -> void:
	var flyer: FlyerModel = model
	var cell: int = BEAT[int(_time * 34.0) % BEAT.size()]
	# The body rises while the wings go down.
	_draw_body(&"moth", cell, UNIT, flyer.facing, Vector2.ONE, 17.0 + (2.5 - cell) * 1.2, flyer.facing * 0.14)

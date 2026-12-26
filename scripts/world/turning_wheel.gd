class_name TurningWheel
extends Node2D
## A gear in the scenery. It is drawn once and only turned.

var _radius: float
var _speed: float
var _color: Color
var _hole: Color


func _init(at: Vector2, radius: float, speed: float, color: Color, hole: Color) -> void:
	position = at
	_radius = radius
	_speed = speed
	_color = color
	_hole = hole


func _process(delta: float) -> void:
	rotation += _speed * delta


func _draw() -> void:
	var batch := PolygonBatch.new()
	DecorPainter.add_gear(batch, Vector2.ZERO, _radius, roundi(_radius / 9.0), 0.0, _color, _hole)
	batch.draw_on(self)

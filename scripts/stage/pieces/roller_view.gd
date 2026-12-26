class_name RollerView
extends PieceView
## A round stone with an angry face that turns as it rolls.

var _angle: float = 0.0
var _last_x: float = 0.0


func sync(delta: float) -> void:
	_angle += (model.rect.position.x - _last_x) / (model.rect.size.x * 0.5)
	_last_x = model.rect.position.x
	super(delta)


func _draw() -> void:
	var roller: RollerModel = model
	if roller.state == RollerModel.State.BROKEN or roller.state == RollerModel.State.WAITING:
		return
	var radius: float = model.rect.size.x * 0.5
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(_angle, Vector2(radius, radius))
	var edge := PackedVector2Array()
	for index: int in 22:
		edge.append(Vector2.from_angle(TAU * index / 22.0) * radius * (1.0 + 0.045 * sin(index * 2.4)))
	batch.add(edge, _theme.stone.darkened(0.6))
	batch.add(_shrink(edge, 0.92), _theme.stone.darkened(0.1))
	batch.add(_shrink(edge, 0.8), _theme.stone.lightened(0.12))
	for spot: Vector3 in [Vector3(-0.5, -0.42, 0.17), Vector3(0.55, 0.35, 0.2), Vector3(-0.3, 0.62, 0.13), Vector3(0.45, -0.55, 0.12)]:
		batch.add(OrganicShape.ellipse(Vector2(spot.x, spot.y) * radius, Vector2(1.0, 0.8) * spot.z * radius, 0.4, 12), _theme.stone.darkened(0.28))
	var moss: PackedVector2Array = OrganicShape.ellipse(Vector2(0.0, -0.82) * radius, Vector2(0.5, 0.16) * radius, 0.0, 14)
	batch.add(moss, _theme.cover)
	# The face always looks where it rolls.
	var side: float = 1.0 if roller.is_chasing() else -1.0
	batch.transform = Transform2D(sin(_time * 9.0) * 0.08, Vector2(radius, radius))
	for index: int in 2:
		var eye := Vector2(side * (0.12 + 0.42 * index), -0.1) * radius
		batch.add(OrganicShape.ellipse(eye, Vector2(0.17, 0.22) * radius, 0.0, 14), Color("fff6dc"))
		batch.add(OrganicShape.ellipse(eye + Vector2(side * 0.05, 0.04) * radius, Vector2(0.08, 0.12) * radius, 0.0, 10), _theme.stone.darkened(0.8))
		var tilt: float = 0.14 if index == 0 else -0.14
		batch.add_line(eye + Vector2(-0.2, -0.22 - tilt * side) * radius, eye + Vector2(0.2, -0.22 + tilt * side) * radius, _theme.stone.darkened(0.8), 0.09 * radius)
	batch.add(OrganicShape.ellipse(Vector2(side * 0.33, 0.38) * radius, Vector2(0.28, 0.13) * radius, 0.0, 14), _theme.stone.darkened(0.8))
	batch.draw_on(self)


func _shrink(shape: PackedVector2Array, scale_by: float) -> PackedVector2Array:
	return Transform2D(0.0, Vector2.ONE * scale_by, 0.0, Vector2.ZERO) * shape

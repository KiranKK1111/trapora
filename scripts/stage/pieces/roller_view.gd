class_name RollerView
extends PieceView
## A round boulder that turns as it rolls.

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
	Sculpture.draw_shadow(self, Vector2(radius, radius * 2.0), radius * 0.8)
	Sculpture.draw(self, &"boulders", 0, Transform2D(_angle, Vector2(radius, radius)), radius / 0.98, _get_stone(0.3))
	var batch := PolygonBatch.new()
	Sculpture.add_roundness(batch, Vector2(radius, radius), radius * 0.97)
	# Dust and splinters behind it.
	var side: float = 1.0 if roller.is_chasing() else -1.0
	for index: int in 7:
		var life: float = fposmod(_time * 2.2 + index * 0.147, 1.0)
		var at := Vector2(radius - side * (radius * 0.7 + life * 80.0), radius * 2.0 - 5.0 - sin(life * PI) * (14.0 + index * 5 % 17))
		batch.add(Transform2D(life * 9.0, at) * PackedVector2Array([Vector2(-4.0, -3.0), Vector2(4.0, -2.0), Vector2(1.0, 4.0)]), Color(_theme.stone.darkened(0.15), 1.0 - life))
	batch.draw_on(self)

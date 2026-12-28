class_name PeelView
extends PieceView
## A banana peel, waiting.

const UNIT: float = 27.0


func _draw() -> void:
	var peel: PeelModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y - 1.0)
	if peel.time < 0.0:
		Sculpture.draw_shadow(self, foot, 30.0)
		Sculpture.draw(self, &"peel", 0, Transform2D(0.0, foot), UNIT)
		return
	# It flies off the other way and spins.
	if peel.time > 1.2:
		return
	var way := Vector2(-peel.side * 260.0 * peel.time, -560.0 * peel.time + 900.0 * peel.time * peel.time)
	Sculpture.draw(self, &"peel", 0, Transform2D(-peel.side * peel.time * 17.0, foot + way), UNIT)

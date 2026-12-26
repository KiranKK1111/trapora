class_name FoodView
extends PieceView
## Food floating above the ground.

var _glow: Sprite2D


func _ready() -> void:
	_glow = _create_glow(FoodModel.SIZE * 0.5, 170.0, Color("ffe08a"), 0.4)
	add_child(_glow)


func _draw() -> void:
	var food: FoodModel = model
	_glow.visible = not food.is_eaten
	if not food.is_eaten:
		var beat: float = sin(_time * 3.2)
		FoodPainter.draw(self, food.spec.variant, FoodModel.SIZE * 0.5 + Vector2(0.0, beat * 4.0), 1.05 + beat * 0.04)

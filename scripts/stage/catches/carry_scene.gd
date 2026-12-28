class_name CarryScene
extends CatchScene
## The owl closes its claws and takes off, with somebody underneath who would rather have stayed.

const CLAWS := Vector2(0.0, 112.0)


func _begin() -> void:
	length = 1.35
	prey.layer = 1
	_view.raise_to(BACK)


func _act(_delta: float) -> void:
	var grip: float = _part(0.0, 0.16)
	var lift: float = maxf(time - 0.16, 0.0)
	var to: Vector2 = _start - CLAWS - _view.model.rect.get_center()
	_view.lunge = to * grip + Vector2(140.0 * lift, -120.0 * lift - 560.0 * lift * lift + 12.0 * sin(time * 18.0))
	prey.at = _start.lerp(_view.model.rect.get_center() + _view.lunge + CLAWS, grip)
	prey.turn = 0.3 * sin(time * 9.0) * grip
	prey.struggle = 1.0
	_say(&"hoot", 0.05)
	_say(&"swoosh", 0.2)
	_say(&"lost", 0.6)


func _draw() -> void:
	_draw_cloud(Vector2(_start.x, prey.floor_y), 0.16, 12, Vector2(120.0, 24.0), 26.0, Color(1.0, 1.0, 1.0, 0.35))

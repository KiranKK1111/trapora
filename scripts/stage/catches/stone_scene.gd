class_name StoneScene
extends CatchScene
## Whoever is seen by the old idols turns to stone, and stone does not last.

const HARD: float = 0.38
const BREAK: float = 0.82
const GREY := Color(0.52, 0.5, 0.49)


func _begin() -> void:
	length = 1.45


func _act(_delta: float) -> void:
	prey.color = Color(GREY, 0.97 * _part(0.0, HARD))
	prey.struggle = 0.5 if time < HARD * 0.6 else -1.0
	prey.at = _start + Vector2(sin(time * 120.0) * 2.2 * _part(0.6, BREAK), 0.0)
	prey.alpha = 1.0 if time < BREAK else 0.0
	_say(&"caught", 0.0)
	_say(&"creak", 0.6)
	_say(&"crumble", BREAK)
	_say(&"lost", BREAK)


func _draw() -> void:
	if time < BREAK:
		var glow: float = 1.0 - _part(0.0, HARD)
		_soft(self, prey.at, Vector2(90.0, 100.0), Color(1.0, 0.35, 0.15, 0.55 * glow))
		return
	var age: float = time - BREAK
	_draw_cloud(_start + Vector2(0.0, 12.0), BREAK, 16, Vector2(80.0, 50.0), 26.0, Color(GREY.lightened(0.3), 0.55))
	for index: int in 20:
		var home := Vector2((index % 4 - 1.5) * 10.0, -30.0 + (index * 0.25) * 13.0)
		var at: Vector2 = _start + home + Vector2(home.x * 4.0 * age + sin(index * 3.0) * 30.0 * age, -90.0 * age * fposmod(index * 0.618, 1.0) + 980.0 * age * age)
		at.y = minf(at.y, prey.floor_y - 5.0)
		Sculpture.draw(self, &"stones", index % 4, Transform2D(index + age * 4.0, at), 12.0 + index % 3 * 5.0, Color(GREY.lightened(0.35), 1.0 - _part(length - 0.2, length)))

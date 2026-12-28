class_name ShockScene
extends CatchScene
## Lightning, or the threads of a jellyfish. Sparks run over the hero until nothing moves any more.

const STOP: float = 0.58
const COLD := Color(0.72, 0.9, 1.0)


func _begin() -> void:
	length = 1.2


func _act(_delta: float) -> void:
	var is_on: bool = time < STOP
	if is_on:
		var beat: int = int(time * 26.0)
		prey.at = _start + Vector2(sin(time * 190.0) * 4.0, cos(time * 143.0) * 2.5)
		prey.turn = 0.09 * sin(time * 120.0)
		prey.color = Color(COLD, 0.85) if beat % 3 == 0 else Color(0.02, 0.03, 0.12, 0.75) if beat % 3 == 1 else Color(COLD, 0.25)
		prey.struggle = 1.0
	else:
		var fall: float = time - STOP
		var down: float = 26.0 * fall + 60.0 * fall * fall if prey.in_water else minf(700.0 * fall * fall, 18.0)
		prey.at = _start + Vector2(0.0, down)
		prey.turn = 0.7 * _part(STOP, STOP + 0.5) if prey.in_water else -1.45 * _part(STOP, STOP + 0.2)
		prey.color = Color(0.05, 0.05, 0.1, 0.5)
		prey.struggle = 0.0
	prey.alpha = 1.0 - _part(length - 0.2, length)
	_say(&"zap", 0.0)
	_say(&"crackle", 0.25)
	_say(&"lost", STOP)


func _draw() -> void:
	if time < STOP:
		var flicker: float = 0.6 + 0.4 * sin(time * 90.0)
		_soft(self, prey.at, Vector2(120.0, 130.0), Color(COLD, 0.5 * flicker))
		var batch := PolygonBatch.new()
		var shape: float = floorf(time * 24.0)
		for index: int in 7:
			var from := Vector2.from_angle(index * 2.4 + shape * 1.3) * Vector2(24.0, 36.0)
			var to := Vector2.from_angle(index * 2.4 + shape * 1.3 + 1.7) * Vector2(40.0, 52.0)
			var middle: Vector2 = (from + to) * 0.62 + Vector2(sin(shape * 5.0 + index) * 14.0, cos(shape * 7.0 + index) * 14.0)
			var line := PackedVector2Array([prey.at + from, prey.at + from.lerp(middle, 0.55) + Vector2(5.0, -4.0), prey.at + middle, prey.at + middle.lerp(to, 0.5) + Vector2(-4.0, 5.0), prey.at + to])
			batch.add_polyline(line, Color(COLD, 0.3), 9.0)
			batch.add_polyline(line, Color(1.0, 1.0, 1.0, 0.95), 2.2)
		batch.draw_on(self)
	elif prey.in_water:
		_draw_air(prey.at, STOP)
	else:
		_draw_cloud(prey.at, STOP, 9, Vector2(26.0, 40.0), 18.0, Color(0.35, 0.35, 0.4, 0.5))

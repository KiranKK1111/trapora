class_name DragScene
extends CatchScene
## The eel does not let go. It takes the hero home, into its hole.

const GRAB: float = 0.12

var _den: Vector2


func _begin() -> void:
	length = 1.25
	prey.layer = 1
	_view.raise_to(BACK)
	_den = (_view as EelView).get_den()


func _act(_delta: float) -> void:
	var fight: float = _part(GRAB, 0.2) * (1.0 - _part(0.6, 0.8))
	var home: float = _part(0.5, 0.95)
	_view.opening = 1.0 - _part(GRAB * 0.6, GRAB) + maxf(sin(time * 16.0), 0.0) * fight
	_view.pull = clampf(home - 0.1 * sin(time * 22.0) * fight, -0.2, 1.0)
	var nose: Vector2 = (_view as EelView).get_nose()
	prey.at = _start.lerp(nose, _part(0.0, GRAB)) + Vector2(sin(time * 25.0) * 9.0 * fight, 0.0)
	prey.turn = 0.45 * sin(time * 25.0) * fight + 0.8 * home
	prey.stretch = Vector2.ONE * lerpf(1.0, 0.55, home)
	prey.struggle = 1.0 - _part(0.7, 0.9)
	prey.alpha = 1.0 - _part(0.84, 0.95)
	_say(&"bite", GRAB)
	_say(&"lost", 0.6)
	_say(&"sink", 0.92)


func _draw() -> void:
	_draw_air(_start, GRAB, 12)
	_draw_air(_den, 0.9, 10)

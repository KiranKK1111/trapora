class_name CrawlerView
extends FoeView
## A large beetle. Its back is round and smooth, so it looks safe to jump on.

const UNIT: float = 28.0
const FRAMES: int = 8

var _look: float = -1.0


func sync(delta: float) -> void:
	_look = move_toward(_look, (model as CrawlerModel).facing, delta * 9.0)
	super(delta)


func _draw() -> void:
	_draw_shadow(27.0)
	# While it turns around it is seen from the front, which is narrow.
	var side: float = _look if absf(_look) > 0.25 else 0.25 * (1.0 if _look >= 0.0 else -1.0)
	_draw_body(&"beetle", int(_time * 15.0) % FRAMES, UNIT, side)

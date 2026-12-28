class_name CrawlerView
extends FoeView
## A large beetle. Its back is round and smooth, so it looks safe to jump on.

const UNIT: float = 28.0
const FRAMES: int = 8


func _draw() -> void:
	_draw_shadow(27.0)
	# A beetle that turns round is seen from the other side at once. It is never squeezed thin on the way, which
	# looked like a sheet of paper that turns.
	_draw_body(&"beetle", int(_time * 15.0) % FRAMES, UNIT, (model as CrawlerModel).facing)

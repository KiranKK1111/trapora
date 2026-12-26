class_name SpikeShape
extends RefCounted
## The deadly part of a row of thorns. It is smaller than the drawing, so near misses survive.

const THORN_HEIGHT: float = 42.0
const HIT_INSET := Vector2(12.0, 14.0)


static func get_deadly_area(cells: Rect2i) -> Rect2:
	var area: Rect2 = Playfield.to_pixels(cells)
	var top: float = area.end.y - THORN_HEIGHT + HIT_INSET.y
	return Rect2(area.position.x + HIT_INSET.x, top, area.size.x - HIT_INSET.x * 2.0, area.end.y - top)

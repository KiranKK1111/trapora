class_name FoodPainter
extends RefCounted
## Draws food. Boxes, food and the creatures that pretend to be food share these pictures.

const UNIT: float = 24.0
const CELLS: Dictionary[StringName, int] = {&"berry": 1, &"star": 2, &"cupcake": 3, &"honey": 4, &"glimmers": 5}
## Other cells of the same sheet: eyes and teeth in the dark, and teeth alone.
const LURKER_SHUT: int = 6
const LURKER_OPEN: int = 7
const MAW_SHUT: int = 8
const MAW_OPEN: int = 9


## [param kind] is a food variant. The picture is about 46 pixels wide and centred on [param at].
static func draw(canvas: CanvasItem, kind: StringName, at: Vector2, size: float = 1.0) -> void:
	draw_at(canvas, kind, Transform2D(0.0, Vector2.ONE * size, 0.0, at))


static func draw_at(canvas: CanvasItem, kind: StringName, place: Transform2D) -> void:
	Sculpture.draw(canvas, &"food", CELLS.get(kind, 0) as int, place, UNIT)

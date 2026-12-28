class_name DoorFace
extends RefCounted
## What looks out of a door that turns out to be alive: the light goes out, and there are eyes and teeth in the dark.

const DARK := Color("07030c")
const TEETH_APART: float = 0.4


## [param half] is half the size of the dark opening, [param open] how far the mouth is open, from 0 to 1.
static func draw(canvas: CanvasItem, at: Vector2, half: Vector2, look: Vector2, open: float) -> void:
	canvas.draw_texture_rect(Sculpture.SOFT, Rect2(at - half * 1.7, half * 3.4), false, Color(DARK, 0.9))
	canvas.draw_colored_polygon(OrganicShape.ellipse(at, half, 0.0, 28), DARK)
	Sculpture.draw(canvas, &"food", FoodPainter.LURKER_OPEN if open > TEETH_APART else FoodPainter.LURKER_SHUT, Transform2D(0.0, at + look * 2.0), half.x * 1.12)

class_name DoorFace
extends RefCounted
## The face a door shows when it turns out to be alive.


## [param open] is how far the mouth is open, from 0 to 1.
static func draw(canvas: CanvasItem, at: Vector2, look: Vector2, open: float) -> void:
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = at + Vector2(side * 11.0, -8.0)
		canvas.draw_circle(eye, 8.5, Color.WHITE, true, -1.0, true)
		canvas.draw_circle(eye + look * 3.0, 4.2, FoodPainter.OUTLINE, true, -1.0, true)
	canvas.draw_colored_polygon(OrganicShape.ellipse(at + Vector2(0.0, 13.0), Vector2(12.0, 3.0 + 8.0 * open), 0.0, 18), FoodPainter.OUTLINE)
	canvas.draw_colored_polygon(OrganicShape.ellipse(at + Vector2(0.0, 15.0 + 4.0 * open), Vector2(7.0, 1.0 + 3.0 * open), 0.0, 14), Color("ff7d7d"))

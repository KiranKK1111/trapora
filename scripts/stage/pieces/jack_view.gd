class_name JackView
extends PieceView
## A spring below a piece of turf. There is nothing to see before it goes off, apart from slightly longer grass.

const SHOW_TIME: float = 0.9


func _draw() -> void:
	var jack: JackModel = model
	var width: float = model.rect.size.x
	var ground := Vector2(width * 0.5, 6.0)
	for index: int in 4:
		var x: float = width * (0.2 + index * 0.2)
		draw_line(Vector2(x, 4.0), Vector2(x + sin(_time * 1.5 + index) * 3.0, -10.0 - index % 2 * 4.0), _theme.cover_highlight, 3.0, true)
	if jack.since_launch > SHOW_TIME:
		return
	var share: float = jack.since_launch / SHOW_TIME
	var height: float = 66.0 * (1.0 - share) * (0.8 + 0.2 * cos(jack.since_launch * 40.0))
	var coil := PackedVector2Array()
	for step: int in 13:
		coil.append(ground + Vector2(-13.0 if step % 2 == 0 else 13.0, -height * step / 12.0))
	draw_polyline(coil, Color("cfd6e6"), 5.0, true)
	draw_colored_polygon(OrganicShape.ellipse(ground - Vector2(0.0, height + 5.0), Vector2(width * 0.62, 9.0), 0.0, 20), _theme.body_top)
	draw_colored_polygon(OrganicShape.ellipse(ground - Vector2(0.0, height + 9.0), Vector2(width * 0.64, 7.0), 0.0, 20), _theme.cover_highlight)

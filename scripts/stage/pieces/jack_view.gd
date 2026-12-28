class_name JackView
extends PieceView
## A spring below a piece of turf. There is nothing to see before it goes off, apart from slightly longer grass.

const SHOW_TIME: float = 0.9


func _draw() -> void:
	var jack: JackModel = model
	var width: float = model.rect.size.x
	var ground := Vector2(width * 0.5, 6.0)
	for index: int in 9:
		var x: float = width * (0.14 + index * 0.09)
		var foot := Vector2(x, 5.0)
		var tip := Vector2(x + (index % 3 - 1) * 5.0 + sin(_time * 1.5 + index) * 2.5, -12.0 - index * 5 % 9)
		draw_colored_polygon(PackedVector2Array([foot - Vector2(2.6, 0.0), tip, foot + Vector2(2.6, 0.0)]), _theme.cover.lerp(_theme.cover_highlight, 0.4 + 0.12 * (index % 4)))
	if jack.since_launch > SHOW_TIME:
		return
	var share: float = jack.since_launch / SHOW_TIME
	var height: float = 66.0 * (1.0 - share) * (0.8 + 0.2 * cos(jack.since_launch * 40.0))
	if height > 1.0:
		Sculpture.draw(self, &"coil", 0, Transform2D(0.0, Vector2(34.0, height / 1.5), 0.0, ground), 1.0)
	draw_colored_polygon(OrganicShape.ellipse(ground - Vector2(0.0, height + 5.0), Vector2(width * 0.62, 9.0), 0.0, 20), _theme.body_top)
	draw_colored_polygon(OrganicShape.ellipse(ground - Vector2(0.0, height + 9.0), Vector2(width * 0.64, 7.0), 0.0, 20), _theme.cover_highlight)

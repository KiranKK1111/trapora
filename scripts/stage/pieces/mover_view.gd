class_name MoverView
extends PieceView
## A mossy raft held up by a glowing crystal.


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(Vector2(model.rect.size.x * 0.5, model.rect.size.y + 12.0), 190.0, theme.door_rim, 0.5))


func _draw() -> void:
	var size: Vector2 = model.rect.size
	var center: float = size.x * 0.5
	var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
	var crystal := PackedVector2Array([Vector2(center - 17.0, size.y - 6.0), Vector2(center + 17.0, size.y - 6.0),
			Vector2(center + 9.0, size.y + 15.0), Vector2(center, size.y + 27.0), Vector2(center - 9.0, size.y + 15.0)])
	draw_colored_polygon(crystal, _theme.door_rim.lerp(_theme.door_core, pulse * 0.6))
	draw_line(Vector2(center - 5.0, size.y), Vector2(center - 2.0, size.y + 19.0), _theme.door_core, 2.0, true)
	var hull := PackedVector2Array([Vector2(0.0, 2.0), Vector2(size.x, 2.0), Vector2(size.x - 5.0, size.y * 0.55),
			Vector2(size.x - 26.0, size.y), Vector2(26.0, size.y), Vector2(5.0, size.y * 0.55)])
	draw_polygon(hull, OrganicShape.vertical_gradient(hull, _theme.body_top.lightened(0.14), _theme.body_bottom, 0.0, size.y))
	for index: int in 3:
		var x: float = size.x * (index + 1) / 4.0
		draw_line(Vector2(x, 13.0), Vector2(x - 4.0, size.y - 5.0), Color(_theme.body_bottom, 0.8), 2.0, true)
	var cover := PackedVector2Array([Vector2(-3.0, 3.0), Vector2(3.0, -3.0), Vector2(size.x - 3.0, -3.0), Vector2(size.x + 3.0, 3.0)])
	for index: int in 13:
		cover.append(Vector2(size.x + 3.0 - (size.x + 6.0) * index / 12.0, 12.0 + 4.0 * sin(index * 2.4)))
	draw_polygon(cover, OrganicShape.vertical_gradient(cover, _theme.cover_highlight, _theme.cover, -3.0, 14.0))
	draw_line(Vector2(2.0, -1.5), Vector2(size.x - 2.0, -1.5), _theme.cover_highlight.lightened(0.25), 3.0)

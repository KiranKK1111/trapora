class_name MoverView
extends PieceView
## A raft of logs held up by a cluster of glowing crystals.


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(Vector2(model.rect.size.x * 0.5, model.rect.size.y + 12.0), 190.0, theme.door_rim, 0.5))


func _draw() -> void:
	var size: Vector2 = model.rect.size
	var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
	Sculpture.draw(self, &"shards", 0, Transform2D(0.0, Vector2(size.x * 0.5, size.y + 8.0)), 21.0, _theme.door_rim.lerp(_theme.door_core, 0.2 + pulse * 0.5))
	Sculpture.draw_long(self, &"raft", 0, Rect2(-3.0, -5.0, size.x + 6.0, size.y + 13.0), 0.16, _get_light())

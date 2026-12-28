class_name SneakyThornsView
extends PieceView
## Thorns that look like all others and open their eyes once they move.


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	var strip := SpikeStrip.new(model.spec.cells, theme)
	strip.position = Vector2.ZERO
	strip.show_behind_parent = true
	add_child(strip)


func _draw() -> void:
	var thorns: SneakyThornsModel = model
	if thorns.time < 0.0:
		return
	var middle := Vector2(model.rect.size.x * 0.5, model.rect.size.y - 10.0)
	var look: float = signf(model.spec.travel.x)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = middle + Vector2(side * 9.0 + look * 2.0, -4.0)
		draw_texture_rect(Sculpture.SOFT, Rect2(eye - Vector2(15.0, 13.0), Vector2(30.0, 26.0)), false, Color(0.02, 0.0, 0.03, 0.95))
		draw_texture_rect(Sculpture.SOFT, Rect2(eye - Vector2(9.0, 7.0), Vector2(18.0, 14.0)), false, Color(1.0, 0.75, 0.2))
		draw_colored_polygon(OrganicShape.ellipse(eye + Vector2(look, 0.0), Vector2(1.3, 4.2), 0.0, 8), Color(0.05, 0.0, 0.02))

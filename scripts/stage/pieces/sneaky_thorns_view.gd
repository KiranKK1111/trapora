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
		draw_circle(middle + Vector2(side * 8.0, 0.0), 6.5, FoeView.EYE_WHITE, true, -1.0, true)
		draw_circle(middle + Vector2(side * 8.0 + look * 2.5, 1.0), 3.0, FoeView.PUPIL, true, -1.0, true)

class_name ShifterView
extends PieceView
## Ground like any other. Only a fine seam at its edges could give it away.


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	var reaches_bottom: bool = model.spec.cells.end.y == Playfield.ROWS
	var open_sides: Array[bool] = [false, false, reaches_bottom]
	add_child(PlatformSkin.new(model.rect.size, theme, roundi(position.x), open_sides, false))


func _draw() -> void:
	pass

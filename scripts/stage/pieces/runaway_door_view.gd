class_name RunawayDoorView
extends PieceView
## The exit, with legs. It gives up only at the very end.

var _door: ExitDoor


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_door = ExitDoor.new(Vector2i.ZERO, theme)
	_door.position = Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	_door.show_behind_parent = true
	add_child(_door)


func sync(delta: float) -> void:
	super(delta)
	var door: RunawayDoorModel = model
	_door.rotation = 0.22 * sin(minf(door.time / RunawayDoorModel.JUMP_TIME, 1.0) * PI)


func _draw() -> void:
	var door: RunawayDoorModel = model
	var is_flying: bool = door.time < RunawayDoorModel.JUMP_TIME
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	if is_flying:
		for side: float in [-1.0, 1.0]:
			var swing: float = sin(_time * 26.0) * side * 12.0
			draw_line(foot + Vector2(side * 14.0, -4.0), foot + Vector2(side * 14.0 + swing, 18.0), _theme.door_frame, 8.0, true)
			draw_colored_polygon(OrganicShape.ellipse(foot + Vector2(side * 14.0 + swing + 5.0, 19.0), Vector2(11.0, 5.0), 0.0, 14), _theme.door_frame_edge)
	if door.jumps > 0:
		var is_caught: bool = door.jumps == door.get_jump_count() and not is_flying
		DoorFace.draw(self, foot + Vector2(0.0, -52.0), Vector2.LEFT, 0.15 if is_caught else 0.7)

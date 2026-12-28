class_name RunawayDoorView
extends PieceView
## The exit, on its own roots. It gives up only at the very end.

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
		# Its roots pull themselves out of the ground and run.
		var bark: Color = ExitDoor.get_bark(_theme)
		for index: int in 6:
			var from: Vector2 = foot + Vector2((index - 2.5) * 13.0, -8.0)
			var swing: float = sin(_time * 26.0 + index * 1.9) * 13.0
			var root: PackedVector2Array = OrganicShape.tapered(from, from + Vector2((index - 2.5) * 5.0 + swing * 0.3, 16.0), from + Vector2((index - 2.5) * 4.0 + swing, 32.0), 9.0, 1.5, 7)
			draw_polygon(root, OrganicShape.vertical_gradient(root, bark, bark.darkened(0.55), from.y, from.y + 30.0))
	if door.jumps > 0:
		var is_caught: bool = door.jumps == door.get_jump_count() and not is_flying
		DoorFace.draw(self, foot + Vector2(0.0, -48.0), Vector2(24.0, 42.0), Vector2.LEFT, 0.15 if is_caught else 0.7)

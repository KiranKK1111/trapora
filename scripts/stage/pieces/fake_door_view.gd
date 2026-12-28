class_name FakeDoorView
extends PieceView
## The exit or a lantern, down to the last detail. Until something in it cannot stop laughing.

const LEAVE_TIME: float = 0.35

var _door: Node2D
var _is_lantern: bool


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_is_lantern = model.spec.variant == FakeDoorModel.LANTERN
	_door = LapLantern.new(Vector2i.ZERO, theme) if _is_lantern else ExitDoor.new(Vector2i.ZERO, theme)
	_door.position = Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	_door.show_behind_parent = true
	add_child(_door)


func sync(delta: float) -> void:
	super(delta)
	var time: float = (model as FakeDoorModel).time
	var left: float = clampf(1.0 - (time - FakeDoorModel.LAUGH_TIME) / LEAVE_TIME, 0.0, 1.0)
	_door.visible = left > 0.0
	_door.scale = Vector2(left, 2.0 - left) if left < 1.0 else Vector2.ONE
	_door.rotation = sin(time * 34.0) * 0.07 if time >= 0.0 else 0.0


func _draw() -> void:
	var time: float = (model as FakeDoorModel).time
	if time >= 0.0 and time < FakeDoorModel.LAUGH_TIME:
		DoorFace.draw(self, _door.position + (LapLantern.LAMP if _is_lantern else Vector2(0.0, -48.0)), Vector2(14.0, 17.0) if _is_lantern else Vector2(24.0, 42.0), Vector2.LEFT, absf(sin(time * 17.0)))

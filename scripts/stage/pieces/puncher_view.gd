class_name PuncherView
extends PieceView
## The exit, until a boxing glove on a spring comes out of it.

const UNIT: float = 35.0

var _door: ExitDoor


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_door = ExitDoor.new(Vector2i.ZERO, theme)
	_door.position = Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	_door.show_behind_parent = true
	add_child(_door)


func sync(delta: float) -> void:
	super(delta)
	var puncher: PuncherModel = model
	# The door holds its breath, then swells with the blow.
	var swell: float = 0.0
	if puncher.state == PuncherModel.State.OPENING:
		swell = -0.12 * puncher.time / PuncherModel.OPEN_TIME
	elif puncher.state == PuncherModel.State.PUNCHING:
		swell = 0.16
	_door.scale = Vector2(1.0 + swell, 1.0 - swell)


func _draw() -> void:
	var puncher: PuncherModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	if puncher.state == PuncherModel.State.SHUT:
		return
	var side: float = signf(model.spec.travel.x)
	DoorFace.draw(self, foot + Vector2(0.0, -48.0), Vector2(24.0, 42.0), Vector2(side, 0.0), 0.1 if puncher.state == PuncherModel.State.OPENING else 0.9)
	var reach: float = puncher.get_extension()
	if reach <= 0.0:
		return
	var is_limp: bool = puncher.state == PuncherModel.State.LIMP
	var from: Vector2 = foot + Vector2(0.0, -40.0)
	var droop: float = minf(puncher.time * 60.0, 22.0) + sin(_time * 5.0) * 2.0 if is_limp else 0.0
	var to: Vector2 = from + Vector2(model.spec.travel.x * Playfield.CELL * reach - side * 24.0, droop)
	var way: Vector2 = to - from
	# The spring is a picture that stands upright.
	Sculpture.draw(self, &"coil", 0, Transform2D(way.angle() + PI * 0.5, Vector2(30.0, maxf(way.length(), 1.0) / 1.5), 0.0, from), 1.0)
	var turn: float = 0.5 * minf(puncher.time * 3.0, 1.0) * side if is_limp else 0.0
	Sculpture.draw(self, &"glove", 0, Transform2D(turn, Vector2(side, 1.0), 0.0, to), UNIT)

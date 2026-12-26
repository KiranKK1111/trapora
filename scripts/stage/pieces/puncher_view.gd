class_name PuncherView
extends PieceView
## The exit, until a boxing glove on a spring comes out of it.

const GLOVE := Color("e8433f")
const CUFF := Color("fff3dc")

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
	DoorFace.draw(self, foot + Vector2(0.0, -62.0), Vector2(side, 0.0), 0.1 if puncher.state == PuncherModel.State.OPENING else 0.9)
	var reach: float = puncher.get_extension()
	if reach <= 0.0:
		return
	var is_limp: bool = puncher.state == PuncherModel.State.LIMP
	var from: Vector2 = foot + Vector2(0.0, -40.0)
	var droop: float = minf(puncher.time * 60.0, 22.0) + sin(_time * 5.0) * 2.0 if is_limp else 0.0
	var to: Vector2 = from + Vector2(model.spec.travel.x * Playfield.CELL * reach - side * 24.0, droop)
	var batch := PolygonBatch.new()
	var coils: int = 9
	var spring := PackedVector2Array([from])
	for index: int in coils:
		spring.append(from.lerp(to, (index + 0.5) / coils) + Vector2(0.0, 11.0 if index % 2 == 0 else -11.0))
	spring.append(to)
	batch.add_polyline(spring, FoodPainter.OUTLINE, 8.0)
	batch.add_polyline(spring, Color("c9d4e6"), 4.4)
	var turn: float = 0.5 * minf(puncher.time * 3.0, 1.0) * side if is_limp else 0.0
	batch.transform = Transform2D(turn, Vector2(side * 1.15, 1.15), 0.0, to)
	add_glove(batch)
	batch.draw_on(self)


## A boxing glove that points to the right.
static func add_glove(batch: PolygonBatch) -> void:
	batch.add(OrganicShape.ellipse(Vector2(14.0, 0.0), Vector2(30.0, 26.0)), FoodPainter.OUTLINE)
	batch.add(PackedVector2Array([Vector2(-22.0, -17.0), Vector2(0.0, -19.0), Vector2(0.0, 19.0), Vector2(-22.0, 17.0)]), FoodPainter.OUTLINE)
	batch.add(OrganicShape.ellipse(Vector2(14.0, 0.0), Vector2(26.5, 22.5)), GLOVE.darkened(0.22))
	batch.add(OrganicShape.ellipse(Vector2(13.0, -3.0), Vector2(24.0, 18.5)), GLOVE)
	batch.add(PackedVector2Array([Vector2(-19.0, -13.5), Vector2(-4.0, -15.5), Vector2(-4.0, 15.5), Vector2(-19.0, 13.5)]), CUFF)
	batch.add_line(Vector2(-12.0, -14.0), Vector2(-12.0, 14.0), GLOVE, 3.0)
	batch.add(OrganicShape.ellipse(Vector2(8.0, 10.0), Vector2(15.0, 8.5), 0.18), FoodPainter.OUTLINE)
	batch.add(OrganicShape.ellipse(Vector2(8.0, 9.5), Vector2(12.0, 5.8), 0.18), GLOVE.lightened(0.1))
	batch.add(OrganicShape.ellipse(Vector2(18.0, -11.0), Vector2(10.0, 4.6), 0.25), Color(1.0, 1.0, 1.0, 0.55))

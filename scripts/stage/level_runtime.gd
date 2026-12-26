class_name LevelRuntime
extends Node2D
## A built level on screen. It shows the state of the simulation and decides nothing.

## Pieces farther from the camera than this are hidden and cost nothing.
const VIEW_DISTANCE: float = 1500.0

var _views: Array[PieceView] = []
var _lanterns: Array[LapLantern] = []
var _glimmers: GlimmerField


func add_piece(view: PieceView) -> void:
	_views.append(view)
	add_child(view)


func add_lantern(lantern: LapLantern) -> void:
	_lanterns.append(lantern)
	add_child(lantern)


func add_glimmers(field: GlimmerField) -> void:
	_glimmers = field
	add_child(field)


## Call after every simulation step.
func sync(camera_x: float, delta: float) -> void:
	for view: PieceView in _views:
		var was_visible: bool = view.visible
		view.visible = view.model.is_near(camera_x, VIEW_DISTANCE)
		if view.visible:
			view.sync(delta)
			if not was_visible:
				view.reset_physics_interpolation()


## Call when the simulation jumped to another state, for example after a respawn.
func reset(camera_x: float) -> void:
	sync(camera_x, 0.0)
	for view: PieceView in _views:
		view.reset_physics_interpolation()


## Lights the lanterns up to the given lap.
func light_lanterns(lap: int) -> void:
	for index: int in _lanterns.size():
		_lanterns[index].set_lit(index <= lap)


## Removes a glimmer and returns where it was.
func take_glimmer(index: int) -> Vector2:
	return _glimmers.take(index)

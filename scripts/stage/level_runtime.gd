class_name LevelRuntime
extends Node2D
## A built level on screen. It shows the state of the simulation and decides nothing.

## Pieces farther from the camera than this are hidden and cost nothing.
const VIEW_DISTANCE: float = 1300.0
## Ground closer than this is there at once. The rest is painted ahead of the player, one block per step, because
## painting a whole level at once would make the game stop for a moment.
const PAINT_DISTANCE: float = 2400.0

var _views: Array[PieceView] = []
var _unpainted: Array[PlatformSkin] = []
var _lanterns: Array[LapLantern] = []
var _glimmers: GlimmerField
var _catch: CatchScene
var _catcher: PieceView


func add_piece(view: PieceView) -> void:
	_views.append(view)
	add_child(view)


func add_block(block: PlatformSkin) -> void:
	block.hide()
	_unpainted.append(block)
	add_child(block)


func add_lantern(lantern: LapLantern) -> void:
	_lanterns.append(lantern)
	add_child(lantern)


func add_glimmers(field: GlimmerField) -> void:
	_glimmers = field
	add_child(field)


## Call after every simulation step.
func sync(camera_x: float, delta: float) -> void:
	if not _unpainted.is_empty():
		_paint_next(camera_x)
	for view: PieceView in _views:
		var was_visible: bool = view.visible
		view.visible = view.model.is_near(camera_x, VIEW_DISTANCE)
		if view.visible:
			view.sync(delta)
			if not was_visible:
				view.reset_physics_interpolation()


## Something got hold of the hero. [param killer] may be null, see [method CatchScenes.create].
func start_catch(killer: PieceModel, prey: Prey, theme: WorldTheme) -> void:
	end_catch()
	for view: PieceView in _views:
		if view.model == killer:
			_catcher = view
	_catch = CatchScenes.create(killer)
	add_child(_catch)
	_catch.setup(prey, _catcher, theme)


## Returns whether the hero is gone.
func advance_catch(delta: float) -> bool:
	if _catch == null:
		return true
	_catch.advance(delta)
	return _catch.is_over()


func get_catch_focus() -> Vector2:
	return _catch.get_focus() if _catch != null else Vector2.INF


func end_catch() -> void:
	if _catch != null:
		_catch.queue_free()
		_catch = null
	if _catcher != null:
		_catcher.release()
		_catcher = null


## Call when the simulation jumped to another state, for example after a respawn.
func reset(camera_x: float) -> void:
	end_catch()
	for block: PlatformSkin in _unpainted:
		if block.get_distance(camera_x) < PAINT_DISTANCE:
			block.show()
	_unpainted = _unpainted.filter(func(block: PlatformSkin) -> bool: return not block.visible)
	sync(camera_x, 0.0)
	for view: PieceView in _views:
		view.reset_physics_interpolation()


func _paint_next(camera_x: float) -> void:
	var nearest: int = 0
	for index: int in _unpainted.size():
		if _unpainted[index].get_distance(camera_x) < _unpainted[nearest].get_distance(camera_x):
			nearest = index
	_unpainted[nearest].show()
	_unpainted.remove_at(nearest)


## Lights the lanterns up to the given lap.
func light_lanterns(lap: int) -> void:
	for index: int in _lanterns.size():
		_lanterns[index].set_lit(index <= lap)


## Removes a glimmer and returns where it was.
func take_glimmer(index: int) -> Vector2:
	return _glimmers.take(index)

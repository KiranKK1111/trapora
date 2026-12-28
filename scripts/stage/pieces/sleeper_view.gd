class_name SleeperView
extends PieceView
## Ground like any other. Then it opens its eyes and stands up.

const UNIT: float = 60.0

var _blink: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	var open_sides: Array[bool] = [false, false, false]
	var skin := PlatformSkin.new(model.rect.size, theme, roundi(position.x), open_sides, true, [false, true])
	skin.show_behind_parent = true
	add_child(skin)


func sync(delta: float) -> void:
	var is_awake: bool = (model as SleeperModel).is_awake()
	_blink = move_toward(_blink, 1.0 if is_awake else 0.0, delta * 5.0)
	super(delta)


func _draw() -> void:
	var sleeper: SleeperModel = model
	var size: Vector2 = model.rect.size
	var is_walking: bool = sleeper.state == SleeperModel.State.WALKING or sleeper.state == SleeperModel.State.RETURNING
	var stone: Color = _get_stone(0.2)
	# Legs of piled rocks reach down into the dark, and swing.
	for side: float in [-1.0, 1.0]:
		var swing: float = sin(sleeper.walked * 0.045) * side * 0.09 if is_walking else 0.0
		var hip := Vector2(size.x * 0.5 + side * size.x * 0.24, size.y - 14.0)
		Sculpture.draw(self, &"giant_leg", 0, Transform2D(-swing, hip) * Transform2D(0.0, Vector2(side, 1.0), 0.0, Vector2(0.0, 212.0)), 62.0, stone)
	# While it sleeps there are only a few odd ridges in the ground. Whoever looks closely can see them.
	var middle := Vector2(size.x * 0.5, size.y * 0.5 + 2.0 * sin(_time * 2.0) * (1.0 - _blink))
	Sculpture.draw(self, &"giant", 0, Transform2D(0.0, middle), UNIT, Color(stone, 0.42 * (1.0 - _blink)))
	if _blink > 0.0:
		var jaw: float = 1.12 if sleeper.state == SleeperModel.State.RISING else 1.0
		Sculpture.draw(self, &"giant", 1, Transform2D(0.0, Vector2(1.0, jaw), 0.0, middle), UNIT, Color(stone, _blink))
		for side: float in [-1.0, 1.0]:
			draw_texture_rect(Sculpture.SOFT, Rect2(middle + Vector2(side * 45.0 - 40.0, -46.0), Vector2(80.0, 80.0)), false, Color(1.0, 0.6, 0.2, 0.4 * _blink))

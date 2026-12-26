class_name EchoView
extends PieceView
## A shadow in the shape of the player, with two small lights where the eyes should be.

const SHADOW := Color("1a0f33")
const LAYERS: Array[float] = [0.22, 0.4, 0.95]

var _way: float = 1.0
var _speed := Vector2.ZERO
var _stride: float = 0.0
var _fade: float = 0.0
var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(model.rect.size * 0.5, 200.0, Color("9a5aff"), 0.55)
	add_child(_glow)


func sync(delta: float) -> void:
	var echo: EchoModel = model
	var moved: Vector2 = echo.rect.position - position
	if delta > 0.0 and moved.length() < 200.0:
		_speed = _speed.lerp(moved / delta, 0.4)
		_stride += absf(moved.x) * 0.055
		if absf(moved.x) > 0.5:
			_way = signf(moved.x)
	_fade = move_toward(_fade, 1.0 if echo.is_out() else 0.0, delta * 5.0)
	_glow.visible = _fade > 0.0
	super(delta)


func _draw() -> void:
	if _fade <= 0.0:
		return
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var batch := PolygonBatch.new()
	var is_flying: bool = absf(_speed.y) > 60.0
	var is_running: bool = absf(_speed.x) > 40.0
	var lean: float = clampf(_speed.x / 420.0, -1.0, 1.0) * 0.16
	for layer: int in 3:
		# Two pale copies behind the real one make it look as if it were smoke.
		var drag: Vector2 = -_speed * 0.028 * (2 - layer)
		var color := Color(SHADOW.lerp(Color("7a3fd0"), 0.45 - 0.2 * layer), _fade * LAYERS[layer])
		batch.transform = Transform2D(lean, foot + drag)
		for side: float in [-1.0, 1.0]:
			var swing: float = (0.7 * side if is_flying else (sin(_stride + PI * maxf(side, 0.0)) if is_running else 0.12 * side))
			batch.add_line(Vector2(side * 4.0, -20.0), Vector2(swing * 15.0, -3.0 - 5.0 * maxf(-swing, 0.0)), color, 9.0)
			batch.add_line(Vector2(0.0, -31.0), Vector2(-swing * 15.0, -22.0), color, 7.0)
		batch.add(OrganicShape.ellipse(Vector2(0.0, -26.0), Vector2(11.0, 14.0), 0.0, 18), color)
		batch.add(OrganicShape.ellipse(Vector2(_way * 1.0, -47.0), Vector2(15.0, 14.5), 0.0, 22), color)
		for index: int in 5:
			var root := Vector2((index - 2) * 6.0, -57.0)
			batch.add(PackedVector2Array([root + Vector2(-5.0, 5.0), root + Vector2((index - 2) * 2.0 - _way * 5.0, -9.0 - 3.0 * sin(_time * 8.0 + index)), root + Vector2(5.0, 5.0)]), color)
	for side: float in [-1.0, 1.0]:
		batch.add(OrganicShape.ellipse(Vector2(_way * 4.0 + side * 5.5, -47.0), Vector2(3.2, 4.4), 0.0, 12), Color(1.0, 0.92, 1.0, _fade))
	batch.draw_on(self)

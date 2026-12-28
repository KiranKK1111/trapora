class_name WheelView
extends PieceView
## A cart wheel of oak and iron, full of spikes. The larger it gets, the hotter its hub.

const EMBER := Color("ff6a2a")

var _angle: float = 0.0
var _last_x: float = 0.0


func sync(delta: float) -> void:
	var x: float = model.rect.get_center().x
	_angle += (x - _last_x) / maxf(model.rect.size.x * 0.5, 1.0)
	_last_x = x
	super(delta)


func _draw() -> void:
	var wheel: WheelModel = model
	if wheel.state == WheelModel.State.WAITING or wheel.state == WheelModel.State.BROKEN:
		return
	var radius: float = model.rect.size.x * 0.5
	Sculpture.draw_shadow(self, Vector2(radius, radius * 2.0), radius * 0.7)
	draw_wheel(self, Vector2(radius, radius), radius, _angle, clampf((radius - 28.0) / 80.0, 0.0, 1.0), _time)


## Also used for the enormous wheel behind the rift. [param heat] goes from 0 to 1.
static func draw_wheel(canvas: CanvasItem, center: Vector2, radius: float, angle: float, heat: float, time: float) -> void:
	var glow: float = heat * (0.75 + 0.2 * sin(time * 11.0))
	canvas.draw_texture_rect(Sculpture.SOFT, Rect2(center - Vector2.ONE * radius * 1.3, Vector2.ONE * radius * 2.6), false, Color(EMBER, 0.4 * glow))
	Sculpture.draw(canvas, &"wheel", 0, Transform2D(angle, center), radius, Color.WHITE.lerp(Color(1.0, 0.82, 0.72), heat))
	# The light falls from above, however the wheel turns.
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(0.0, center)
	for index: int in 48:
		var from := Vector2.from_angle(TAU * index / 48.0)
		var to := Vector2.from_angle(TAU * (index + 1) / 48.0)
		var light: float = from.dot(Vector2(0.55, -0.835))
		batch.add(PackedVector2Array([from * radius * 0.66, from * radius * 0.79, to * radius * 0.79, to * radius * 0.66]), Color(1.0, 0.95, 0.85, 0.24 * light) if light > 0.0 else Color(0.02, 0.01, 0.06, -0.5 * light))
	batch.draw_on(canvas)
	var core: float = radius * (0.34 + 0.1 * glow)
	canvas.draw_texture_rect(Sculpture.SOFT, Rect2(center - Vector2.ONE * core, Vector2.ONE * core * 2.0), false, Color(EMBER.lightened(0.35), glow))

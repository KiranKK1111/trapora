class_name RewinderView
extends PieceView
## An alarm clock on two small feet. It sleeps like a stone, and wakes up in a very bad mood.

const BODY := Color("ef5d6c")
const FACE := Color("fff8e6")
const BELL := Color("ffcf5a")
const EDGE := FoodPainter.OUTLINE

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(model.rect.size * 0.5, 250.0, Color("7fb8ff"), 0.45)
	add_child(_glow)


func _draw() -> void:
	var clock: RewinderModel = model
	_glow.visible = clock.state == RewinderModel.State.RINGING or clock.state == RewinderModel.State.DASHING
	if clock.state == RewinderModel.State.GONE:
		return
	var is_awake: bool = clock.state != RewinderModel.State.ASLEEP
	var is_dashing: bool = clock.state == RewinderModel.State.DASHING
	var side: float = signf(float(clock.spec.travel.x))
	var ring: float = sin(_time * 60.0) * 0.16 if clock.state == RewinderModel.State.RINGING else 0.0
	var hop: float = absf(sin(_time * 15.0)) * 9.0 if is_dashing else 0.0
	var breath: float = 1.0 + (0.0 if is_awake else 0.025 * sin(_time * 2.2))
	var batch := PolygonBatch.new()
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	batch.transform = Transform2D(0.0, foot)
	for index: int in 2:
		var step: float = sin(_time * 30.0 + PI * index) * 12.0 if is_dashing else 0.0
		var sole := Vector2((index * 2 - 1) * 13.0 + step, -3.0 - maxf(step, 0.0) * 0.4)
		batch.add_line(Vector2((index * 2 - 1) * 11.0, -14.0 - hop), sole, EDGE, 7.0)
		batch.add(OrganicShape.ellipse(sole + Vector2(side * 3.0, 0.0), Vector2(9.0, 5.0), 0.0, 12), EDGE)
	batch.transform = Transform2D(ring + (side * 0.16 if is_dashing else 0.0), Vector2.ONE * breath, 0.0, foot - Vector2(0.0, 31.0 + hop))
	for index: int in 2:
		var way: float = index * 2 - 1
		batch.add_line(Vector2.ZERO, Vector2(way * 18.0, -26.0), EDGE, 6.0)
		batch.add(OrganicShape.ellipse(Vector2(way * 18.0, -26.0), Vector2(13.0, 9.5), way * 0.62, 16), EDGE)
		batch.add(OrganicShape.ellipse(Vector2(way * 18.0, -26.5), Vector2(10.4, 7.2), way * 0.62, 16), BELL)
	batch.add_line(Vector2(0.0, -24.0), Vector2(sin(_time * 60.0) * 9.0 if is_awake else 0.0, -36.0), EDGE, 5.0)
	batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2(28.0, 28.0)), EDGE)
	batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2(25.0, 25.0)), BODY)
	batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2(20.0, 20.0)), EDGE)
	batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2(18.0, 18.0)), FACE)
	for index: int in 12:
		var way := Vector2.from_angle(TAU * index / 12.0)
		batch.add_line(way * 14.5, way * 17.0, Color("b0a08c"), 2.0)
	if is_awake:
		# The hands run backwards, which should be warning enough.
		for hand: Vector2 in [Vector2(8.0, 11.0), Vector2(12.0, 23.0)]:
			batch.add_line(Vector2.ZERO, Vector2.from_angle(-_time * hand.y) * hand.x, BODY.darkened(0.2), 2.8)
	for index: int in 2:
		var eye := Vector2(side * 3.0 + (index * 2 - 1) * 7.0, -4.0)
		if is_awake:
			batch.add(OrganicShape.ellipse(eye, Vector2(4.4, 5.2), 0.0, 12), EDGE)
			batch.add(OrganicShape.ellipse(eye + Vector2(-1.0, -1.5), Vector2(1.5, 1.8), 0.0, 8), Color.WHITE)
			var inner: float = 1.0 - index * 2.0
			batch.add_line(eye + Vector2(-6.0 * inner, -10.0), eye + Vector2(5.0 * inner, -5.5), EDGE, 3.0)
		else:
			batch.add_line(eye + Vector2(-4.0, 0.0), eye + Vector2(0.0, 2.4), EDGE, 2.4)
			batch.add_line(eye + Vector2(0.0, 2.4), eye + Vector2(4.0, 0.0), EDGE, 2.4)
	batch.add(OrganicShape.ellipse(Vector2(side * 3.0, 8.0), Vector2(6.0, 5.0) if is_awake else Vector2(2.4, 1.4 + 1.0 * sin(_time * 2.2)), 0.0, 14), EDGE)
	batch.transform = Transform2D.IDENTITY
	batch.draw_on(self)

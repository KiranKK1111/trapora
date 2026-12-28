class_name RewinderView
extends PieceView
## A brass alarm clock on two claws. It sleeps like a stone, and wakes up in a very bad mood.

const UNIT: float = 31.0
const HAND := Color("1d1614")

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
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	Sculpture.draw_shadow(self, foot, 28.0)
	for index: int in 2:
		var step: float = sin(_time * 30.0 + PI * index) * 12.0 if is_dashing else 0.0
		var sole := Vector2((index * 2 - 1) * 12.0 + step, -4.0 - maxf(step, 0.0) * 0.5)
		Sculpture.draw(self, &"clock", 2, Transform2D(0.0, Vector2(side, 1.0), 0.0, foot + sole), UNIT * 0.95)
	var place := Transform2D(ring + (side * 0.16 if is_dashing else 0.0), Vector2.ONE * breath, 0.0, foot - Vector2(0.0, 32.0 + hop))
	Sculpture.draw(self, &"clock", 1 if is_awake else 0, place, UNIT, Color.WHITE if is_awake else Color(0.78, 0.78, 0.84))
	var batch := PolygonBatch.new()
	batch.transform = place
	# Awake, the hands run backwards, which should be warning enough.
	for hand: Vector3 in [Vector3(11.0, 11.0, 3.2), Vector3(18.0, 23.0, 2.0)]:
		var way := Vector2.from_angle(-_time * hand.y if is_awake else hand.y * 0.4)
		batch.add(PackedVector2Array([way * -4.0 + way.orthogonal() * hand.z * 0.7, way * hand.x, way * -4.0 - way.orthogonal() * hand.z * 0.7]), HAND)
	batch.draw_on(self)

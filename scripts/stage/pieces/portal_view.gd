class_name PortalView
extends PieceView
## The door of a lift between two places: a round frame with a slowly turning whirl behind it.

const OPENING := Vector2(27.0, 47.0)
const EDGE := FoodPainter.OUTLINE

var _flash: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(model.rect.size * 0.5, 300.0, theme.accent, 0.5))


func sync(delta: float) -> void:
	_flash = 1.0 if (model as PortalModel).rest > PortalModel.REST_TIME * 0.8 else move_toward(_flash, 0.0, delta * 2.0)
	super(delta)


func _draw() -> void:
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var middle: Vector2 = foot - Vector2(0.0, OPENING.y + 4.0)
	var batch := PolygonBatch.new()
	batch.add(PackedVector2Array([foot + Vector2(-40.0, 1.0), foot + Vector2(-30.0, -12.0), foot + Vector2(30.0, -12.0), foot + Vector2(40.0, 1.0)]), EDGE)
	batch.add(PackedVector2Array([foot + Vector2(-34.0, 0.0), foot + Vector2(-27.0, -9.0), foot + Vector2(27.0, -9.0), foot + Vector2(34.0, 0.0)]), _theme.door_frame.lightened(0.15))
	for ring: Vector2 in [Vector2(15.0, 0.0), Vector2(11.0, 1.0), Vector2(3.0, 2.0)]:
		var color: Color = [EDGE, _theme.door_frame, _theme.door_frame_edge][int(ring.y)]
		batch.add(OrganicShape.ellipse(middle, OPENING + Vector2.ONE * ring.x, 0.0, 36), color)
	batch.add(OrganicShape.ellipse(middle, OPENING, 0.0, 36), _theme.accent.darkened(0.62))
	# The whirl: rings that shrink towards the middle, and sparks that follow them.
	for index: int in 5:
		var share: float = fposmod(index / 5.0 - _time * 0.32, 1.0)
		var color: Color = _theme.accent.lerp(Color.WHITE, 1.0 - share)
		batch.add(OrganicShape.ellipse(middle, OPENING * share, 0.0, 28), Color(color, 0.16 + 0.3 * (1.0 - share)))
	for index: int in 9:
		var share: float = fposmod(index * 0.37 - _time * 0.45, 1.0)
		var at: Vector2 = middle + Vector2.from_angle(index * 2.4 + _time * 2.6 + share * 3.0) * OPENING * share * 0.94
		batch.add(OrganicShape.ellipse(at, Vector2(2.8, 2.8) * (0.5 + share), 0.0, 8), Color(1.0, 1.0, 1.0, 0.9))
	batch.add(OrganicShape.ellipse(middle, OPENING * (0.4 + _flash), 0.0, 24), Color(1.0, 1.0, 1.0, 0.8 * _flash))
	# Three lamps run around the frame.
	for index: int in 10:
		var lamp: Vector2 = middle + Vector2.from_angle(TAU * index / 10.0) * (OPENING + Vector2(8.0, 8.0))
		var is_lit: bool = (index + int(_time * 7.0)) % 5 == 0
		batch.add(OrganicShape.ellipse(lamp, Vector2(3.4, 3.4), 0.0, 10), Color("fff6b8") if is_lit else _theme.door_frame.darkened(0.4))
	batch.draw_on(self)

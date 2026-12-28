class_name SwapperView
extends PieceView
## A small wizard in a heavy robe. Nobody has ever seen his face.

const UNIT: float = 36.0
const GOLD := Color("ffd45a")
const VIOLET := Color("a88aff")

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(model.rect.size * 0.5, 280.0, Color("a88aff"), 0.4)
	add_child(_glow)


func _draw() -> void:
	var swapper: SwapperModel = model
	_glow.visible = swapper.state != SwapperModel.State.DONE
	if swapper.state == SwapperModel.State.DONE:
		return
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var batch := PolygonBatch.new()
	var is_chanting: bool = swapper.state == SwapperModel.State.CHANTING
	var charge: float = swapper.time / SwapperModel.CHANT_TIME if is_chanting else 0.0
	var side: float = signf(float(model.spec.travel.x))
	if swapper.state == SwapperModel.State.AWAY:
		side = -side
		_add_ring(batch, foot - Vector2(0.0, 40.0), swapper.time)
	batch.draw_on(self)
	Sculpture.draw_shadow(self, foot, 30.0)
	var place := Transform2D(sin(_time * 30.0) * 0.03 * charge + 0.015 * sin(_time * 2.4), Vector2(side, 1.0), 0.0, foot - Vector2(0.0, charge * 12.0))
	Sculpture.draw(self, &"mage", 1 if is_chanting else 0, place, UNIT, _get_light(0.1))
	# The stone in his staff burns while he speaks.
	var stone: Vector2 = place * (Vector2(17.5, -80.0) if is_chanting else Vector2(26.0, -65.0))
	var size: float = 26.0 + 74.0 * charge + 5.0 * sin(_time * 14.0)
	draw_texture_rect(Sculpture.SOFT, Rect2(stone - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(VIOLET.lightened(0.4), 0.55 + 0.4 * charge))
	if not is_chanting:
		return
	batch = PolygonBatch.new()
	for index: int in 14:
		var angle: float = _time * 6.0 + TAU * index / 14.0
		var at: Vector2 = foot + Vector2(cos(angle) * 50.0, -50.0 + sin(angle * 1.5) * 56.0) * Vector2(charge, 1.0)
		batch.add(create_star(at, 2.5 + 3.0 * (index % 3) * charge, angle), Color(VIOLET.lerp(GOLD, index / 13.0).lightened(0.35), 0.9))
	batch.draw_on(self)


func _add_ring(batch: PolygonBatch, center: Vector2, time: float) -> void:
	if time > 0.45:
		return
	var share: float = time / 0.45
	for index: int in 20:
		var way := Vector2.from_angle(TAU * index / 20.0)
		batch.add_line(center + way * 80.0 * share, center + way * (80.0 * share + 26.0 * (1.0 - share)), Color(GOLD.lerp(VIOLET, index % 2), 1.0 - share), 6.0)


## Also circles around a dizzy boss.
static func create_star(center: Vector2, size: float, angle: float) -> PackedVector2Array:
	# A convex diamond with cut corners reads as a star at this size, and needs only one shape.
	var star := PackedVector2Array()
	for index: int in 8:
		star.append(center + Vector2.from_angle(angle + TAU * index / 8.0) * size * (1.0 if index % 2 == 0 else 0.62))
	return star

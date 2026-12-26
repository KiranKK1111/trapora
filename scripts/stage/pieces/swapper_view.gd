class_name SwapperView
extends PieceView
## A small magician with a tall hat, a cape and a wand. His hat is the only thing about him that is tall.

const CLOTH := Color("5b3fd0")
const LINING := Color("ff5f8f")
const SKIN := Color("8fe0c0")
const GOLD := Color("ffd45a")
const EDGE := FoodPainter.OUTLINE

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
	var bob: float = sin(_time * 3.2) * 2.5 - charge * 10.0
	batch.transform = Transform2D(sin(_time * 30.0) * 0.05 * charge, foot + Vector2(0.0, bob))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -bob), Vector2(24.0, 4.0), 0.0, 16), Color(0.02, 0.02, 0.08, 0.3))
	# Cape, body, face, hat.
	var sway: float = sin(_time * 2.4) * 4.0
	batch.add(PackedVector2Array([Vector2(-12.0, -48.0), Vector2(12.0, -48.0), Vector2(31.0 + sway, -1.0), Vector2(-31.0 + sway, -1.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-10.0, -46.0), Vector2(10.0, -46.0), Vector2(27.0 + sway, -4.0), Vector2(-27.0 + sway, -4.0)]), LINING)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -23.0), Vector2(18.0, 23.0), 0.0, 20), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -23.0), Vector2(15.5, 20.5), 0.0, 20), CLOTH)
	for y: float in [-30.0, -20.0, -10.0]:
		batch.add(OrganicShape.ellipse(Vector2(side * 4.0, y), Vector2(2.3, 2.3), 0.0, 8), GOLD)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -56.0), Vector2(20.0, 17.0), 0.0, 22), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -56.0), Vector2(17.5, 14.5), 0.0, 22), SKIN)
	for index: int in 2:
		var eye := Vector2(side * 4.0 + (index - 0.5) * 14.0, -58.0)
		if is_chanting:
			batch.add_line(eye - Vector2(4.5, 0.0), eye + Vector2(4.5, 0.0), EDGE, 2.8)
		else:
			batch.add(OrganicShape.ellipse(eye, Vector2(4.6, 5.6), 0.0, 14), Color.WHITE)
			batch.add(OrganicShape.ellipse(eye + Vector2(side * 1.6, 0.5), Vector2(2.5, 3.5), 0.0, 10), EDGE)
		batch.add_line(Vector2(0.0, -49.0), Vector2((index * 2 - 1) * 15.0, -52.0 + sin(_time * 5.0) * 1.5), EDGE, 3.4)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -69.0), Vector2(26.0, 5.5), 0.0, 20), EDGE)
	batch.add(PackedVector2Array([Vector2(-16.0, -70.0), Vector2(-19.0, -104.0), Vector2(19.0, -104.0), Vector2(16.0, -70.0)]), EDGE)
	batch.add(PackedVector2Array([Vector2(-13.5, -72.0), Vector2(-16.0, -101.5), Vector2(16.0, -101.5), Vector2(13.5, -72.0)]), CLOTH.darkened(0.3))
	batch.add(PackedVector2Array([Vector2(-13.5, -72.0), Vector2(-14.4, -80.0), Vector2(14.4, -80.0), Vector2(13.5, -72.0)]), LINING)
	batch.add_line(Vector2(-10.0, -84.0), Vector2(-11.0, -98.0), Color(1.0, 1.0, 1.0, 0.25), 4.0)
	# The wand draws circles while he speaks.
	var hand := Vector2(side * 22.0, -32.0 - charge * 16.0)
	var tip: Vector2 = hand + Vector2.from_angle(-PI * 0.5 + side * 0.6 + sin(_time * 16.0) * 0.8 * charge) * 30.0
	batch.add_line(hand, tip, EDGE, 6.0)
	batch.add_line(hand, tip, Color("f4ecff"), 2.8)
	batch.add(OrganicShape.ellipse(hand, Vector2(6.0, 6.0), 0.0, 12), SKIN)
	batch.add(create_star(tip, 9.0 + charge * 9.0, _time * 3.0), GOLD)
	for index: int in 7 if is_chanting else 0:
		var angle: float = _time * 6.0 + TAU * index / 7.0
		batch.add(create_star(Vector2(0.0, -46.0) + Vector2(cos(angle) * 46.0, sin(angle) * 56.0) * charge, 6.0, angle), Color(LINING.lerp(GOLD, index / 6.0), 0.9))
	batch.draw_on(self)


func _add_ring(batch: PolygonBatch, center: Vector2, time: float) -> void:
	if time > 0.45:
		return
	var share: float = time / 0.45
	for index: int in 20:
		var way := Vector2.from_angle(TAU * index / 20.0)
		batch.add_line(center + way * 80.0 * share, center + way * (80.0 * share + 26.0 * (1.0 - share)), Color(GOLD.lerp(LINING, index % 2), 1.0 - share), 6.0)


## Also circles around a dizzy boss.
static func create_star(center: Vector2, size: float, angle: float) -> PackedVector2Array:
	# A convex diamond with cut corners reads as a star at this size, and needs only one shape.
	var star := PackedVector2Array()
	for index: int in 8:
		star.append(center + Vector2.from_angle(angle + TAU * index / 8.0) * size * (1.0 if index % 2 == 0 else 0.62))
	return star

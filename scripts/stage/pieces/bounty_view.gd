class_name BountyView
extends PieceView
## A treasure chest. While it is hidden, only a rare twinkle gives it away.

const WOOD := Color("a8552f")
const GOLD := Color("ffcf4a")
const EDGE := FoodPainter.OUTLINE
const TWINKLE_PAUSE: float = 3.4

var _glow: Sprite2D
var _gone_for: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(model.rect.size * 0.5, 260.0, GOLD, 0.45)
	add_child(_glow)


func sync(delta: float) -> void:
	_gone_for = _gone_for + delta if (model as BountyModel).state == BountyModel.State.GONE else 0.0
	super(delta)


func _draw() -> void:
	var bounty: BountyModel = model
	_glow.visible = bounty.state != BountyModel.State.HIDDEN and bounty.state != BountyModel.State.GONE
	var batch := PolygonBatch.new()
	var size: Vector2 = model.rect.size
	match bounty.state:
		BountyModel.State.HIDDEN:
			var moment: float = fposmod(_time, TWINKLE_PAUSE)
			if moment < 0.5:
				_add_twinkle(batch, Vector2(size.x * 0.5, size.y - 8.0), 13.0 * sin(moment / 0.5 * PI), 0.9)
		BountyModel.State.GONE:
			_add_coins(batch, size)
		_:
			_add_chest(batch, bounty, size)
	batch.draw_on(self)


func _add_chest(batch: PolygonBatch, bounty: BountyModel, size: Vector2) -> void:
	var share: float = 1.0
	if bounty.state == BountyModel.State.POPPING:
		share = clampf(bounty.time / BountyModel.POP_TIME, 0.0, 1.0)
	var hop: float = sin(share * PI) * 46.0 if share < 1.0 else 0.0
	var is_lively: bool = bounty.spec.variant == BountyModel.LIVELY
	var is_leaping: bool = bounty.state == BountyModel.State.LEAPING
	var shiver: float = sin(_time * 40.0) * 1.6 if is_lively and not is_leaping else 0.0
	var foot := Vector2(size.x * 0.5 + shiver, size.y - hop)
	batch.transform = Transform2D(sin(_time * 14.0) * 0.12 if is_leaping else 0.0, Vector2.ONE * minf(0.3 + share, 1.0), 0.0, foot)
	if is_lively:
		for side: float in [-1.0, 1.0]:
			var kick: float = sin(_time * 24.0 + side) * 9.0 if is_leaping else 0.0
			batch.add_line(Vector2(side * 13.0, -14.0), Vector2(side * 15.0 + kick, 0.0), EDGE, 9.0)
			batch.add(OrganicShape.ellipse(Vector2(side * 15.0 + kick + 3.0, -1.0), Vector2(9.0, 5.0), 0.0, 12), EDGE)
	var lift: float = 9.0 if is_lively else 0.0
	var gap: float = 5.0 + 3.0 * sin(_time * 9.0) if is_lively else 3.0
	batch.add(_box(Vector2(0.0, -14.0 - lift), Vector2(29.0, 16.0)), EDGE)
	batch.add(_box(Vector2(0.0, -14.0 - lift), Vector2(26.0, 13.0)), WOOD)
	batch.add(_box(Vector2(0.0, -8.0 - lift), Vector2(26.0, 6.0)), WOOD.darkened(0.22))
	batch.add(_box(Vector2(0.0, -29.0 - lift - gap * 0.4), Vector2(25.0, 3.0 + gap * 0.5)), Color("fff0a8"))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -32.0 - lift - gap), Vector2(30.0, 15.0), 0.0, 22), EDGE)
	batch.add(OrganicShape.ellipse(Vector2(0.0, -32.0 - lift - gap), Vector2(27.0, 12.0), 0.0, 22), WOOD.lightened(0.16))
	batch.add(OrganicShape.ellipse(Vector2(-6.0, -37.0 - lift - gap), Vector2(15.0, 4.0), -0.1, 14), Color(1.0, 1.0, 1.0, 0.25))
	for x: float in [-17.0, 17.0]:
		batch.add_line(Vector2(x, -2.0 - lift), Vector2(x, -26.0 - lift), GOLD, 5.0)
		batch.add_line(Vector2(x, -31.0 - lift - gap), Vector2(x * 0.9, -40.0 - lift - gap), GOLD, 5.0)
	if is_lively:
		for side: float in [-1.0, 1.0]:
			batch.add(OrganicShape.ellipse(Vector2(side * 9.0, -34.0 - lift - gap), Vector2(7.0, 8.0), 0.0, 14), EDGE)
			batch.add(OrganicShape.ellipse(Vector2(side * 9.0, -34.0 - lift - gap), Vector2(5.4, 6.4), 0.0, 14), Color.WHITE)
			batch.add(OrganicShape.ellipse(Vector2(side * 9.0 + 1.5, -33.0 - lift - gap), Vector2(2.6, 3.4), 0.0, 10), EDGE)
	else:
		batch.add(_box(Vector2(0.0, -20.0 - lift), Vector2(6.5, 8.0)), EDGE)
		batch.add(_box(Vector2(0.0, -20.0 - lift), Vector2(4.4, 6.0)), GOLD)
	batch.transform = Transform2D.IDENTITY
	_add_twinkle(batch, Vector2(size.x * 0.5 + 24.0, size.y - 48.0 - lift), 9.0 * absf(sin(_time * 3.0)), 1.0)


## The prize flies out in all directions.
func _add_coins(batch: PolygonBatch, size: Vector2) -> void:
	if _gone_for > 0.9 or (model as BountyModel).leaps >= BountyModel.LEAPS:
		return
	for index: int in 12:
		var way := Vector2.from_angle(-PI * (0.1 + 0.8 * index / 11.0)) * (230.0 + 60.0 * (index % 3))
		var at: Vector2 = size * 0.5 + way * _gone_for + Vector2(0.0, 520.0 * _gone_for * _gone_for)
		var turn: float = absf(cos(_gone_for * 12.0 + index))
		batch.add(OrganicShape.ellipse(at, Vector2(10.0 * turn + 1.5, 10.5), 0.0, 14), EDGE)
		batch.add(OrganicShape.ellipse(at, Vector2(8.0 * turn + 0.6, 8.4), 0.0, 14), GOLD)


func _add_twinkle(batch: PolygonBatch, at: Vector2, size: float, strength: float) -> void:
	for turn: int in 2:
		var way := Vector2(size, 0.0) if turn == 0 else Vector2(0.0, size)
		var side: Vector2 = way.orthogonal() * 0.18
		batch.add(PackedVector2Array([at - way, at + side, at + way, at - side]), Color(1.0, 0.97, 0.8, strength))


func _box(center: Vector2, half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([center - half, center + Vector2(half.x, -half.y), center + half, center + Vector2(-half.x, half.y)])

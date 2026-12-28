class_name BountyView
extends PieceView
## A treasure chest. While it is hidden, only a rare twinkle gives it away.

const UNIT: float = 40.0
const GOLD := Color("ffcf4a")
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
			_draw_coins(size)
		_:
			_draw_chest(bounty, size)
			_add_twinkle(batch, Vector2(size.x * 0.5 + 24.0, size.y - 48.0), 9.0 * absf(sin(_time * 3.0)), 1.0)
	batch.draw_on(self)


## The lively one is the home of a hermit crab, and the crab wants to keep it.
func _draw_chest(bounty: BountyModel, size: Vector2) -> void:
	var share: float = 1.0
	if bounty.state == BountyModel.State.POPPING:
		share = clampf(bounty.time / BountyModel.POP_TIME, 0.0, 1.0)
	var hop: float = sin(share * PI) * 46.0 if share < 1.0 else 0.0
	var is_lively: bool = bounty.spec.variant == BountyModel.LIVELY
	var is_leaping: bool = bounty.state == BountyModel.State.LEAPING
	var shiver: float = sin(_time * 40.0) * 1.2 if is_lively and not is_leaping else 0.0
	var foot := Vector2(size.x * 0.5 + shiver, size.y - hop)
	Sculpture.draw_shadow(self, Vector2(size.x * 0.5, size.y), 34.0, 1.0 - hop / 90.0)
	var cell: int = (1 + int(_time * (14.0 if is_leaping else 5.0)) % 2) if is_lively else 0
	Sculpture.draw(self, &"chest", cell, Transform2D(sin(_time * 14.0) * 0.12 if is_leaping else 0.0, Vector2.ONE * minf(0.3 + share, 1.0), 0.0, foot), UNIT, _get_light(0.1))


## The prize flies out in all directions.
func _draw_coins(size: Vector2) -> void:
	if _gone_for > 0.9 or (model as BountyModel).leaps >= BountyModel.LEAPS:
		return
	for index: int in 12:
		var way := Vector2.from_angle(-PI * (0.1 + 0.8 * index / 11.0)) * (230.0 + 60.0 * (index % 3))
		var at: Vector2 = size * 0.5 + way * _gone_for + Vector2(0.0, 520.0 * _gone_for * _gone_for)
		var turn: float = cos(_gone_for * 12.0 + index)
		Sculpture.draw(self, &"coin", 0, Transform2D(0.3, Vector2(signf(turn) * maxf(absf(turn), 0.12), 1.0), 0.0, at), 11.5, Color.WHITE.darkened(0.25 * (1.0 - absf(turn))))


func _add_twinkle(batch: PolygonBatch, at: Vector2, size: float, strength: float) -> void:
	for turn: int in 2:
		var way := Vector2(size, 0.0) if turn == 0 else Vector2(0.0, size)
		var side: Vector2 = way.orthogonal() * 0.18
		batch.add(PackedVector2Array([at - way, at + side, at + way, at - side]), Color(1.0, 0.97, 0.8, strength))

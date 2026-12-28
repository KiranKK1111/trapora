class_name GiftView
extends PieceView
## A wrapped box. From outside nobody can tell what is in it.

const UNIT: float = 32.0
const BUMP_TIME: float = 0.2
const RISE_TIME: float = 0.8

var _open_for: float = 0.0
var _glow: Sprite2D


func _ready() -> void:
	_glow = _create_glow(model.rect.size * 0.5, 190.0, _theme.door_rim, 0.35)
	add_child(_glow)


func sync(delta: float) -> void:
	_open_for = _open_for + delta if (model as GiftModel).is_open else 0.0
	super(delta)


func _draw() -> void:
	var gift: GiftModel = model
	var middle: Vector2 = model.rect.size * 0.5
	_glow.visible = not gift.is_open
	if gift.is_open:
		_draw_content(gift, middle)
	var bump: float = sin(clampf(_open_for / BUMP_TIME, 0.0, 1.0) * PI) * 13.0
	var place := Transform2D(0.0, middle + Vector2(0.0, sin(_time * 2.4) * 2.0 * float(not gift.is_open) - bump))
	if gift.is_open:
		Sculpture.draw(self, &"gift", 2, place, UNIT, _theme.stone.lerp(Color("b08a60"), 0.6))
		return
	Sculpture.draw(self, &"gift", 0, place, UNIT, _theme.mushroom.lightened(0.12))
	Sculpture.draw(self, &"gift", 1, place, UNIT)


func _draw_content(gift: GiftModel, middle: Vector2) -> void:
	if gift.spec.variant != GiftModel.THORNS:
		var share: float = _open_for / RISE_TIME
		if share < 1.0:
			var height: float = 92.0 * (1.0 - pow(1.0 - share, 3.0))
			FoodPainter.draw(self, gift.spec.variant, middle - Vector2(0.0, height), 1.1 * minf((1.0 - share) * 4.0, 1.0))
		return
	var length: float = 0.0
	if gift.time < GiftModel.WARNING_TIME:
		length = 8.0 + 4.0 * sin(gift.time * 50.0)
	elif gift.has_thorns_out():
		length = GiftModel.THORN_LENGTH + 6.0
	if length > 0.0:
		var batch := PolygonBatch.new()
		for index: int in 3:
			var foot := Vector2(12.0 + index * 18.0, model.rect.size.y - 4.0)
			ThornPainter.add(batch, _theme, foot, foot + Vector2(3.0, length * 0.5), foot + Vector2((index - 1) * 4.0, length + 4.0), minf(19.0, length * 0.8))
		batch.draw_on(self)

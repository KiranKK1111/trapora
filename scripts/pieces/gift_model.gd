class_name GiftModel
extends PieceModel
## A box that opens when hit from below. It holds something good, or thorns that shoot out downwards.

const THORNS := &"thorns"
const WARNING_TIME: float = 0.34
const THORN_TIME: float = 0.8
const THORN_LENGTH: float = 58.0

var is_open: bool
var time: float


func reset() -> void:
	is_open = false
	time = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(_player: PlayerProbe, delta: float) -> void:
	time += delta
	if spec.variant == THORNS and is_open and time >= WARNING_TIME and time - delta < WARNING_TIME:
		event = &"ambush"


func copy_state(from: PieceModel) -> void:
	is_open = (from as GiftModel).is_open
	time = (from as GiftModel).time


func is_solid() -> bool:
	return true


func bump() -> void:
	if is_open:
		return
	is_open = true
	time = 0.0
	event = &"stir" if spec.variant == THORNS else &"gift"
	if spec.variant != THORNS:
		reward = spec.variant


func has_thorns_out() -> bool:
	return spec.variant == THORNS and is_open and time >= WARNING_TIME and time < WARNING_TIME + THORN_TIME


func overlaps(player: Rect2) -> bool:
	return has_thorns_out() and Rect2(rect.position.x + 9.0, rect.end.y, rect.size.x - 18.0, THORN_LENGTH).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return -1 if not is_open else (mini(int(time * 6.0), 8) if spec.variant == THORNS else 0)

class_name DraftModel
extends PieceModel
## An area of air that does something to the player: wind that blows whoever jumps, or dizzy mist that swaps left and right.

const MIRROR := &"mirror"
const WIND := &"wind"
## The travel tells the direction, the period the strength in steps of this many pixels per square second.
const STRENGTH: float = 100.0
const WAKE_RATE: float = 5.0

## Rises to 1 while the player is inside, for the view.
var strength: float


func reset() -> void:
	strength = 0.0
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	var is_inside: bool = rect.intersects(player.get_rect()) and (is_mirror() or not player.on_floor)
	if is_inside and strength == 0.0:
		event = &"swirl"
	strength = move_toward(strength, 1.0 if is_inside else 0.0, WAKE_RATE * delta)


func copy_state(from: PieceModel) -> void:
	strength = (from as DraftModel).strength


func touch(_player: PlayerProbe) -> Contact:
	return Contact.SWAY


func is_mirror() -> bool:
	return spec.variant == MIRROR


func get_push() -> Vector2:
	return Vector2.ZERO if is_mirror() else Vector2(spec.travel) * spec.period * STRENGTH

class_name ShifterModel
extends PieceModel
## Ground that looks like any other until it is triggered. Then it moves away, once, and stays there.

const DELAY: float = 0.07
const SPEED: float = 640.0
const FALL_GRAVITY: float = 2500.0

## Seconds since it was triggered, or -1.
var time: float


func reset() -> void:
	time = -1.0
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	if time >= 0.0:
		time += delta
		_place()
	elif PieceTrigger.is_met(spec, rect, player):
		time = 0.0
		event = &"shift"


func copy_state(from: PieceModel) -> void:
	time = (from as ShifterModel).time
	_place()


func is_solid() -> bool:
	return true


func get_state_key() -> int:
	return -1 if time < 0.0 else mini(int(time * 8.0), 20)


func _place() -> void:
	rect = Playfield.to_pixels(spec.cells)
	var moving: float = maxf(time - DELAY, 0.0)
	var way := Vector2(spec.travel * Playfield.CELL)
	# Downwards it falls, in other directions it is pushed.
	var covered: float = 0.5 * FALL_GRAVITY * moving * moving if way.y > 0.0 else SPEED * moving
	rect.position += way.limit_length(covered)

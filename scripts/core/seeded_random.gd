class_name SeededRandom
extends RefCounted
## A small random generator (xorshift32) that belongs to the project.
##
## Godot does not promise that its own generator stays the same between versions, which would change every level.
## Only integers are used, so results are equal on every device.

const MASK: int = 0xFFFFFFFF
const FALLBACK_STATE: int = 0x9E3779B9

var _state: int


func _init(p_seed: int) -> void:
	_state = scramble(p_seed)
	if _state == 0:
		_state = FALLBACK_STATE


## Mixes the bits of a number, so neighbouring seeds give unrelated sequences.
static func scramble(value: int) -> int:
	var mixed: int = (value ^ (value >> 32)) & MASK
	mixed = ((mixed ^ (mixed >> 16)) * 0x45D9F3B) & MASK
	mixed = ((mixed ^ (mixed >> 16)) * 0x45D9F3B) & MASK
	return mixed ^ (mixed >> 16)


static func combine(first: int, second: int) -> int:
	return scramble(scramble(first) * 31 + second + 1)


func next() -> int:
	_state ^= (_state << 13) & MASK
	_state ^= _state >> 17
	_state ^= (_state << 5) & MASK
	return _state


## A number from [param low] to [param high], both included.
func between(low: int, high: int) -> int:
	return low + next() % (high - low + 1) if high > low else low


func chance(percent: int) -> bool:
	return next() % 100 < percent

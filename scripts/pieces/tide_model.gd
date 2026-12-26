class_name TideModel
extends PieceModel
## A sea of fire that breathes. Whoever is on low ground when it rises is lost.

## Parts of a cycle, in percent of its length: low, boiling, rising, high. It sinks for the rest.
const LOW: float = 0.46
const BOILING: float = 0.6
const RISING: float = 0.68
const HIGH: float = 0.84
const LOW_Y: float = 930.0
const BOILING_Y: float = 872.0
const HIGH_Y: float = 752.0
const TOLERANCE: float = 10.0

## Seconds in the current cycle. The period is its length in tenths of a second.
var time: float


func reset() -> void:
	time = 0.0
	_place()


func step(_player: PlayerProbe, delta: float) -> void:
	var before: float = get_share()
	time = fmod(time + delta, spec.period * 0.1)
	_place()
	if before < LOW and get_share() >= LOW:
		event = &"boil"
	elif before < BOILING and get_share() >= BOILING:
		event = &"surge"


## Position in the cycle, from 0 to 1.
func get_share() -> float:
	return time / (spec.period * 0.1)


func copy_state(from: PieceModel) -> void:
	time = (from as TideModel).time
	_place()


func overlaps(player: Rect2) -> bool:
	return player.end.y > rect.position.y + TOLERANCE


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return int(get_share() * 24.0)


func _place() -> void:
	var share: float = get_share()
	var y: float = LOW_Y
	if share >= HIGH:
		y = lerpf(HIGH_Y, LOW_Y, smoothstep(HIGH, 1.0, share))
	elif share >= RISING:
		y = HIGH_Y
	elif share >= BOILING:
		y = lerpf(BOILING_Y, HIGH_Y, smoothstep(BOILING, RISING, share))
	elif share >= LOW:
		y = lerpf(LOW_Y, BOILING_Y, smoothstep(LOW, BOILING, share))
	var home: Rect2 = Playfield.to_pixels(spec.cells)
	# travel.x is how much farther it reaches, in cells.
	rect = Rect2(home.position.x, y, home.size.x + spec.travel.x * Playfield.CELL, home.end.y - y + 200.0)

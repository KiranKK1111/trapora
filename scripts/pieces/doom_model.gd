class_name DoomModel
extends PieceModel
## The great wheel of an engine, which comes rolling from the left and never stops. The only way is forward.

const WHEEL := &"wheel"
## It never falls back farther than this, so nobody ever feels safe.
const LAG: float = 470.0
## At first it is farther away, and comes into the picture from the side.
const FIRST_LAG: float = 960.0
const LAG_RATE: float = 520.0
const RETREAT_SPEED: float = 900.0
const DEPTH: float = 2200.0
const INSET: float = 26.0
## It gives up this far before the end.
const END_MARGIN: float = 480.0
## It does not run past somebody who still has powers left, but stays on top of them.
const HOLD: float = 90.0

var is_awake: bool
## The front, in pixels.
var edge: float
## How far behind the player it can be right now.
var _lag: float


## The period is the speed in pixels per second, and the reach is where the player wakes it.
func reset() -> void:
	is_awake = false
	edge = Playfield.to_pixels(spec.cells).position.x - 260.0
	_lag = FIRST_LAG
	_place()


func step(player: PlayerProbe, delta: float) -> void:
	if not is_awake:
		if player.feet.x > Playfield.to_pixels(spec.cells).position.x + spec.reach and player.feet.x < _to_x:
			is_awake = true
			event = &"doom"
		return
	if player.feet.x > _to_x + END_MARGIN * 0.5:
		# The player has got away.
		edge = maxf(edge - RETREAT_SPEED * delta, _from_x - END_MARGIN)
	else:
		_lag = move_toward(_lag, LAG, LAG_RATE * delta)
		var ahead: float = minf(edge + spec.period * delta, maxf(edge, player.feet.x + HOLD))
		edge = minf(maxf(ahead, player.feet.x - _lag), maxf(_to_x - END_MARGIN, edge))
	_place()


func copy_state(from: PieceModel) -> void:
	is_awake = (from as DoomModel).is_awake
	edge = (from as DoomModel).edge
	_lag = (from as DoomModel)._lag
	rect = from.rect


func overlaps(player: Rect2) -> bool:
	return is_awake and player.position.x < edge - INSET


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL


func get_state_key() -> int:
	return int(edge / 130.0) if is_awake else -1


func _place() -> void:
	rect = Rect2(edge - DEPTH, 0.0, DEPTH, Playfield.SCREEN.y)

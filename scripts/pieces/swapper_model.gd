class_name SwapperModel
extends PieceModel
## A magician who knows one trick: trading places with the player.

enum State { READY, CHANTING, AWAY, DONE }

## Performs only once.
const ONCE := &"once"
const CHANT_TIME: float = 0.55
const AWAY_TIME: float = 1.5
const GRAVITY: float = 2400.0

var state: State
var time: float
var _fall_speed: float
var _is_falling: bool


## travel.x and the period are the first cell, seen from the magician, and the number of cells of the place he watches.
func reset() -> void:
	state = State.READY
	time = 0.0
	_fall_speed = 0.0
	_is_falling = false
	rect = Playfield.to_pixels(spec.cells)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.READY:
			var stage_x: float = (spec.cells.position.x + spec.travel.x) * Playfield.CELL
			if player.feet.x >= stage_x and player.feet.x < stage_x + spec.period * Playfield.CELL:
				_enter(State.CHANTING)
				event = &"chant"
		State.CHANTING:
			if time >= CHANT_TIME:
				_enter(State.AWAY)
				event = &"swap"
				rect.position = player.feet - Vector2(rect.size.x * 0.5, rect.size.y)
				_is_falling = not player.on_floor
		State.AWAY:
			if _is_falling:
				_fall_speed += GRAVITY * delta
				rect.position.y += _fall_speed * delta
			if time >= AWAY_TIME:
				var is_over: bool = spec.variant == ONCE
				reset()
				event = &"poof"
				if is_over:
					state = State.DONE


## Where the player goes in this step.
func get_warp() -> Vector2:
	if state != State.AWAY or time > 0.0:
		return Vector2.INF
	var home: Rect2 = Playfield.to_pixels(spec.cells)
	return Vector2(home.get_center().x, home.end.y)


func copy_state(from: PieceModel) -> void:
	var other: SwapperModel = from
	state = other.state
	time = other.time
	rect = other.rect
	_fall_speed = other._fall_speed
	_is_falling = other._is_falling


func get_state_key() -> int:
	return state * 100 + (0 if state == State.READY or state == State.DONE else int(time * 8.0))


func _enter(next: State) -> void:
	state = next
	time = 0.0

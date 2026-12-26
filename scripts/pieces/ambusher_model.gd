class_name AmbusherModel
extends PieceModel
## Thorns that hide in the ground. They stir when someone comes near, then shoot up for a moment.

enum State { HIDDEN, STIRRING, UP, RESTING }

const TRIGGER_DISTANCE: float = 165.0
const WARNING_TIME: float = 0.42
const UP_TIME: float = 0.95
const REST_TIME: float = 1.3
const HEIGHT: float = 44.0

var state: State
var time: float


func reset() -> void:
	state = State.HIDDEN
	time = 0.0
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(area.position.x + 8.0, area.end.y - HEIGHT, area.size.x - 16.0, HEIGHT)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.HIDDEN:
			var distance: float = maxf(rect.position.x - player.feet.x, player.feet.x - rect.end.x)
			if distance < TRIGGER_DISTANCE:
				_enter(State.STIRRING)
				event = &"stir"
		State.STIRRING:
			if time >= WARNING_TIME:
				_enter(State.UP)
				event = &"ambush"
		State.UP:
			if time >= UP_TIME:
				_enter(State.RESTING)
		State.RESTING:
			if time >= REST_TIME:
				_enter(State.HIDDEN)


func copy_state(from: PieceModel) -> void:
	var other: AmbusherModel = from
	state = other.state
	time = other.time


func touch(_player: PlayerProbe) -> Contact:
	return Contact.KILL if state == State.UP else Contact.NONE


func get_state_key() -> int:
	return state * 100 + (int(time * 6.0) if state != State.HIDDEN else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0

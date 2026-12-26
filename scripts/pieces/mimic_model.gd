class_name MimicModel
extends FoeModel
## Something that looks like food until a player comes close. Then it grows legs and gives chase.

const SIZE := Vector2(44.0, 44.0)
const WAKING_TIME: float = 0.32
const SPEED: float = 175.0

enum State { CALM, WAKING, CHASING }

var state: State
var time: float
var facing: float


func reset() -> void:
	is_squashed = false
	state = State.CALM
	time = 0.0
	facing = -1.0
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(Vector2(area.get_center().x - SIZE.x * 0.5, area.end.y - SIZE.y - 6.0), SIZE)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	if is_squashed:
		return
	var distance: float = player.feet.x - rect.get_center().x
	match state:
		State.CALM:
			if absf(distance) < spec.reach:
				state = State.WAKING
				time = 0.0
				facing = signf(distance)
				event = &"tease"
		State.WAKING:
			if time >= WAKING_TIME:
				state = State.CHASING
		State.CHASING:
			var area: Rect2 = Playfield.to_pixels(spec.cells)
			rect.position.x += facing * SPEED * delta
			if rect.position.x < area.position.x:
				facing = 1.0
			elif rect.end.x > area.end.x:
				facing = -1.0


func copy_state(from: PieceModel) -> void:
	var other: MimicModel = from
	is_squashed = other.is_squashed
	state = other.state
	time = other.time
	facing = other.facing
	rect = other.rect


func touch(player: PlayerProbe) -> Contact:
	return super(player) if state == State.CHASING else Contact.NONE


func is_target() -> bool:
	return super() and state != State.CALM


func get_state_key() -> int:
	if is_squashed:
		return -1
	return state * 10000 + (int(rect.position.x / 24.0) * 2 + int(facing > 0.0) if state == State.CHASING else int(time * 6.0) * int(state == State.WAKING))

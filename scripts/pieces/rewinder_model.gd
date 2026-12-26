class_name RewinderModel
extends PieceModel
## An alarm clock that hates being woken. Whoever it catches is sent back to the lap before.

enum State { ASLEEP, RINGING, DASHING, GONE }

const SIZE: float = 54.0
const RING_TIME: float = 0.5
const SPEED: float = 430.0
const INSET: float = 8.0

var state: State
var time: float


func reset() -> void:
	state = State.ASLEEP
	time = 0.0
	var home: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(home.get_center().x - SIZE * 0.5, home.end.y - SIZE, SIZE, SIZE)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.ASLEEP:
			if absf(player.feet.x - rect.get_center().x) < spec.reach:
				state = State.RINGING
				time = 0.0
				event = &"alarm"
		State.RINGING:
			if time >= RING_TIME:
				state = State.DASHING
		State.DASHING:
			# travel.x is how far it runs, in cells.
			rect.position.x += signf(spec.travel.x) * SPEED * delta
			if absf(rect.get_center().x - (spec.cells.position.x + 0.5) * Playfield.CELL) >= absi(spec.travel.x) * Playfield.CELL:
				state = State.GONE
				event = &"poof"


func copy_state(from: PieceModel) -> void:
	state = (from as RewinderModel).state
	time = (from as RewinderModel).time
	rect = from.rect


func overlaps(player: Rect2) -> bool:
	return state != State.GONE and rect.grow(-INSET).intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	return Contact.REWIND


func get_state_key() -> int:
	return state * 10000 + (int(time * 10.0) if state == State.RINGING else (int(rect.position.x / 30.0) if state == State.DASHING else 0))

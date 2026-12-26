class_name DropperModel
extends PieceModel
## A spiky pod on a vine. It trembles when someone comes near, then falls and bursts on the ground.

enum State { HANGING, TREMBLING, FALLING, BURST }

const RADIUS: float = 24.0
const WARNING_TIME: float = 0.35
const GRAVITY: float = 2100.0

var state: State
var time: float
var _speed: float


func reset() -> void:
	state = State.HANGING
	time = 0.0
	_speed = 0.0
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(area.get_center() - Vector2(RADIUS, RADIUS), Vector2(RADIUS, RADIUS) * 2.0)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta
	match state:
		State.HANGING:
			if absf(player.feet.x - rect.get_center().x) < spec.travel.x * Playfield.CELL and player.feet.y > rect.end.y:
				_enter(State.TREMBLING)
				event = &"stir"
		State.TREMBLING:
			if time >= WARNING_TIME:
				_enter(State.FALLING)
		State.FALLING:
			_speed += GRAVITY * delta
			rect.position.y += _speed * delta
			# travel.y is the number of cells between the pod's cell and the floor.
			if rect.end.y >= (spec.cells.end.y + spec.travel.y) * Playfield.CELL:
				_enter(State.BURST)
				event = &"burst"


func copy_state(from: PieceModel) -> void:
	var other: DropperModel = from
	state = other.state
	time = other.time
	rect = other.rect
	_speed = other._speed


func touch(player: PlayerProbe) -> Contact:
	if state == State.BURST:
		return Contact.NONE
	return Contact.KILL if rect.grow(-7.0).intersects(player.get_rect()) else Contact.NONE


func get_state_key() -> int:
	return state * 100 + (int(time * 6.0) if state == State.TREMBLING or state == State.FALLING else 0)


func _enter(next: State) -> void:
	state = next
	time = 0.0

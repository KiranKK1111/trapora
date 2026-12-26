class_name HunterModel
extends SwimmerModel
## A shark that waits outside the picture. It takes aim, dashes through its water, and comes back for more.

enum State { LURKING, AIMING, DASHING, TURNING }

const SIZE := Vector2(168.0, 70.0)
const AIM_TIME: float = 0.75
const TURN_TIME: float = 1.5
const SPEED: float = 470.0
## How fast it follows a swimmer up and down while it dashes. Slower than everybody can swim.
const STEERING: float = 55.0
const AIMING_RATE: float = 6.0
## How far away it aims from.
const DISTANCE: float = 760.0

var state: State
var time: float
## The direction of the dash.
var way: float


## travel.x is the direction of the first dash.
func reset() -> void:
	is_squashed = false
	state = State.LURKING
	time = 0.0
	way = signf(spec.travel.x)
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(area.get_center() - Vector2(way * (area.size.x * 0.5 + DISTANCE), 0.0) - SIZE * 0.5, SIZE)


func is_near(x: float, distance: float) -> bool:
	return super(x, distance + DISTANCE)


func step(player: PlayerProbe, delta: float) -> void:
	if is_squashed:
		return
	time += delta
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	var goal: float = clampf(player.feet.y - PlayerProbe.SIZE.y * 0.5, area.position.y + SIZE.y * 0.5, area.end.y - SIZE.y * 0.5) - SIZE.y * 0.5
	match state:
		State.LURKING:
			if player.in_water and player.feet.x > area.position.x + spec.reach and player.feet.x < area.end.x:
				_enter(State.AIMING)
				rect.position = Vector2(player.feet.x - way * DISTANCE - SIZE.x * 0.5, goal)
				event = &"hunt"
		State.AIMING:
			rect.position.x = player.feet.x - way * DISTANCE - SIZE.x * 0.5
			rect.position.y = lerpf(rect.position.y, goal, 1.0 - exp(-AIMING_RATE * delta))
			if time >= AIM_TIME:
				_enter(State.DASHING)
		State.DASHING:
			rect.position.x += way * SPEED * delta
			rect.position.y = move_toward(rect.position.y, goal, STEERING * delta)
			if (rect.get_center().x - player.feet.x) * way > DISTANCE * 0.8:
				way = -way
				_enter(State.TURNING)
		State.TURNING:
			# It gives up when its water has been crossed.
			if time >= TURN_TIME and player.feet.x > area.position.x and player.feet.x < area.end.x:
				_enter(State.AIMING)
				event = &"hunt"


func copy_state(from: PieceModel) -> void:
	var other: HunterModel = from
	is_squashed = other.is_squashed
	state = other.state
	time = other.time
	way = other.way
	rect = other.rect


## Only a shark that attacks can be touched.
func overlaps(player: Rect2) -> bool:
	return state == State.DASHING and rect.intersects(player)


func is_target() -> bool:
	return not is_squashed and state == State.DASHING


func get_state_key() -> int:
	if is_squashed or state == State.LURKING:
		return -1
	return state * 1_000_000 + (int(rect.position.x / 40.0) * 40 + int(rect.position.y / 40.0) if state == State.DASHING else int(time * 6.0))


func _enter(next: State) -> void:
	state = next
	time = 0.0

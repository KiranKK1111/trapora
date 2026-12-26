class_name KettleModel
extends RulerModel
## Old Clank, a walking kettle. It spits hot cannonballs until it overheats and the lid pops open.

enum State { AWAY, DROPPING, AIMING, THROWING, OPEN, HOPPING, HURT, BEATEN }

const SIZE := Vector2(150.0, 122.0)
const OPEN_HEIGHT: float = 100.0
const DROP_TIME: float = 0.7
const AIM_TIME: float = 0.8
const OPEN_TIME: float = 3.4
const HOP_TIME: float = 1.05
const HOP_HEIGHT: float = 420.0
const BALL_RADIUS: float = 25.0
const BALL_SPEED: float = 430.0
## Every other ball bounces, so that running under it is better than jumping.
const BALL_BOUNCE: float = 190.0
const BALL_BEAT: float = 0.95
const PAUSES: Array[float] = [0.95, 0.85, 0.75]

class Ball:
	extends RefCounted
	var position: Vector2
	var way: float
	var age: float
	var is_bouncing: bool

var state: State
var balls: Array[Ball] = []
var _thrown: int
var _from: float
var _to: float


func reset() -> void:
	_begin()
	state = State.AWAY
	balls.clear()
	_thrown = 0
	_from = _arena.end.x - SIZE.x * 0.5 - 60.0
	_to = _from
	_place(_from, 1100.0)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta * (_get_pace() if state in [State.AIMING, State.THROWING] else 1.0)
	_roll(delta)
	match state:
		State.AWAY:
			if player.feet.x > _arena.position.x + spec.reach:
				_enter(State.DROPPING)
		State.DROPPING:
			var share: float = minf(time / DROP_TIME, 1.0)
			_place(_from, 1100.0 * (1.0 - share * share))
			if share == 1.0:
				_enter(State.AIMING)
				event = &"clank"
		State.AIMING:
			facing = 1.0 if player.feet.x > rect.get_center().x else -1.0
			if time >= AIM_TIME:
				_enter(State.THROWING)
				_throw()
		State.THROWING:
			if time >= PAUSES[MAX_HEALTH - health]:
				if _thrown >= 3 + MAX_HEALTH - health:
					_enter(State.OPEN)
					event = &"boss_dizzy"
				else:
					time = 0.0
					_throw()
		State.OPEN:
			if time >= OPEN_TIME:
				_hop()
		State.HOPPING:
			var share: float = minf(time / HOP_TIME, 1.0)
			_place(lerpf(_from, _to, share), 4.0 * HOP_HEIGHT * share * (1.0 - share))
			if share == 1.0:
				_enter(State.AIMING)
				event = &"clank"
		State.HURT:
			if time >= HURT_TIME:
				_hop()
		State.BEATEN:
			_say_farewell(delta)


func is_open() -> bool:
	return state == State.OPEN


func is_away() -> bool:
	return state == State.AWAY or state == State.HURT or state == State.BEATEN


func is_beaten() -> bool:
	return state == State.BEATEN


func copy_state(from: PieceModel) -> void:
	var other: KettleModel = from
	state = other.state
	time = other.time
	health = other.health
	facing = other.facing
	rect = other.rect
	_thrown = other._thrown
	_from = other._from
	_to = other._to
	balls.clear()
	for ball: Ball in other.balls:
		var twin := Ball.new()
		twin.position = ball.position
		twin.way = ball.way
		twin.age = ball.age
		twin.is_bouncing = ball.is_bouncing
		balls.append(twin)


func overlaps(player: Rect2) -> bool:
	return super(player) or _is_hit(player)


func touch(player: PlayerProbe) -> Contact:
	if _is_hit(player.get_rect()):
		return Contact.KILL
	return super(player)


func get_state_key() -> int:
	return ((health * 10 + state) * 100 + int(time * 8.0)) * 1000 + (int(balls[0].position.x / 40.0) if not balls.is_empty() else 0)


func _is_hit(player: Rect2) -> bool:
	for ball: Ball in balls:
		if ball.position.distance_to(ball.position.clamp(player.position, player.end)) < BALL_RADIUS * 0.8:
			return true
	return false


func _suffer() -> void:
	balls.clear()
	_enter(State.BEATEN if health == 0 else State.HURT)


func _throw() -> void:
	var ball := Ball.new()
	ball.way = facing
	ball.is_bouncing = _thrown % 2 == 1
	ball.position = Vector2(rect.get_center().x + facing * SIZE.x * 0.5, _arena.end.y - BALL_RADIUS)
	balls.append(ball)
	_thrown += 1
	event = &"spit"


func _roll(delta: float) -> void:
	for index: int in range(balls.size() - 1, -1, -1):
		var ball: Ball = balls[index]
		ball.age += delta
		ball.position.x += ball.way * BALL_SPEED * delta
		if ball.is_bouncing:
			ball.position.y = _arena.end.y - BALL_RADIUS - BALL_BOUNCE * absf(sin(PI * ball.age / BALL_BEAT))
		if ball.position.x < _arena.position.x - 200.0 or ball.position.x > _arena.end.x + 200.0:
			balls.remove_at(index)


## To the other end of the arena.
func _hop() -> void:
	balls.clear()
	_enter(State.HOPPING)
	_thrown = 0
	_from = rect.get_center().x
	_to = _arena.position.x + SIZE.x * 0.5 + 60.0 if _from > _arena.get_center().x else _arena.end.x - SIZE.x * 0.5 - 60.0


func _place(x: float, height: float) -> void:
	rect = Rect2(x - SIZE.x * 0.5, _arena.end.y - SIZE.y - height, SIZE.x, SIZE.y)


func _enter(next: State) -> void:
	state = next
	time = 0.0
	if state == State.OPEN:
		rect = Rect2(rect.position.x, _arena.end.y - OPEN_HEIGHT, SIZE.x, OPEN_HEIGHT)
	elif state != State.AWAY and state != State.DROPPING:
		_place(rect.get_center().x, 0.0)

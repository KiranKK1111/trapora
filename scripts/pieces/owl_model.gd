class_name OwlModel
extends RulerModel
## The Midnight Owl. It dives so hard that its beak gets stuck, and sometimes it sweeps along the ground instead.

enum State { AWAY, ARRIVING, HOVERING, AIMING, DIVING, STUCK, RISING, LEAVING, SWEEPING, HURT, BEATEN }

const SIZE := Vector2(134.0, 98.0)
const HOVER_Y: float = 405.0
const HOVER_SPEED: float = 400.0
const HOVER_TIME: float = 1.25
const AIM_TIME: float = 0.42
const DIVE_TIME: float = 0.3
const STUCK_TIME: float = 2.3
const RISE_TIME: float = 0.55
const LEAVE_TIME: float = 1.0
const SWEEP_SPEED: float = 610.0

var state: State
var _turn: int
var _from: Vector2


func reset() -> void:
	_begin()
	state = State.AWAY
	_turn = 0
	_from = Vector2(_arena.get_center().x + 260.0, -200.0)
	_put(_from)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta * (_get_pace() if state in [State.HOVERING, State.AIMING, State.LEAVING] else 1.0)
	var at: Vector2 = rect.get_center()
	match state:
		State.AWAY:
			if player.feet.x > _arena.position.x + spec.reach:
				_enter(State.ARRIVING)
				event = &"hoot"
		State.ARRIVING:
			_put(_from.lerp(Vector2(_from.x, HOVER_Y), smoothstep(0.0, 1.0, time)))
			if time >= 1.0:
				_enter(State.HOVERING)
		State.HOVERING:
			facing = 1.0 if player.feet.x > at.x else -1.0
			_put(Vector2(move_toward(at.x, _keep_inside(player.feet.x), HOVER_SPEED * _get_pace() * delta), HOVER_Y + 14.0 * sin(time * 5.0)))
			if time >= HOVER_TIME:
				_turn += 1
				# Unhurt it only knows one trick.
				_enter(State.LEAVING if health < MAX_HEALTH and _turn % 2 == 0 else State.AIMING)
				event = &"hoot"
		State.AIMING:
			if time >= AIM_TIME:
				_enter(State.DIVING)
				event = &"swoosh"
		State.DIVING:
			_put(Vector2(_from.x, lerpf(_from.y, _get_ground(), minf(time / DIVE_TIME, 1.0))))
			if time >= DIVE_TIME:
				_enter(State.STUCK)
				event = &"boss_crash"
		State.STUCK:
			if time >= STUCK_TIME:
				_enter(State.RISING)
				event = &"pop"
		State.RISING:
			_put(_from.lerp(Vector2(_from.x, HOVER_Y), smoothstep(0.0, 1.0, time / RISE_TIME)))
			if time >= RISE_TIME:
				_enter(State.HOVERING)
		State.LEAVING:
			# To the side that is farther away from the player, first along the ceiling and then down.
			var side: float = _arena.position.x + SIZE.x * 0.5 if facing > 0.0 else _arena.end.x - SIZE.x * 0.5
			var share: float = minf(time / LEAVE_TIME, 1.0)
			_put(Vector2(lerpf(_from.x, side, smoothstep(0.0, 0.6, share)), lerpf(HOVER_Y, _get_ground(), smoothstep(0.55, 1.0, share))))
			if share == 1.0:
				_enter(State.SWEEPING)
				event = &"swoosh"
		State.SWEEPING:
			var x: float = at.x + facing * SWEEP_SPEED * delta
			_put(Vector2(_keep_inside(x), at.y))
			if x != _keep_inside(x):
				_enter(State.RISING)
		State.HURT:
			_put(_from.lerp(Vector2(_from.x, HOVER_Y), smoothstep(0.35, 1.0, time / HURT_TIME)))
			if time >= HURT_TIME:
				_enter(State.HOVERING)
		State.BEATEN:
			_say_farewell(delta)


func is_open() -> bool:
	return state == State.STUCK


func is_away() -> bool:
	return state == State.AWAY or state == State.HURT or state == State.BEATEN


func is_beaten() -> bool:
	return state == State.BEATEN


func copy_state(from: PieceModel) -> void:
	var other: OwlModel = from
	state = other.state
	time = other.time
	health = other.health
	facing = other.facing
	rect = other.rect
	_turn = other._turn
	_from = other._from


func get_state_key() -> int:
	return ((health * 20 + state) * 1000 + int(rect.position.x / 40.0)) * 100 + int(time * 8.0)


func _suffer() -> void:
	_turn = 0
	_enter(State.BEATEN if health == 0 else State.HURT)


func _get_ground() -> float:
	return _arena.end.y - SIZE.y * 0.5


func _put(center: Vector2) -> void:
	rect = Rect2(center - SIZE * 0.5, SIZE)


func _enter(next: State) -> void:
	state = next
	time = 0.0
	_from = rect.get_center()

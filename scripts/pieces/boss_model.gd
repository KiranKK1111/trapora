class_name BossModel
extends PieceModel
## The Grand Grump, who rules the arena between the worlds. Spikes guard his crown, except while he is dizzy.

enum State { ABOVE, DROPPING, THINKING, CROUCHING, LEAPING, SNORTING, CHARGING, DIZZY, HURT, BEATEN }

const HEALTH: int = 3
const SIZE := Vector2(156.0, 118.0)
const DIZZY_HEIGHT: float = 88.0
const INSET := Vector2(15.0, 16.0)
const STOMP_DEPTH: float = 34.0
const STOMP_SPEED: float = 900.0
const KICK: float = 560.0
const DROP_TIME: float = 0.7
const THINK_TIME: float = 0.5
const CROUCH_TIME: float = 0.42
const LEAP_TIME: float = 0.86
const LEAP_HEIGHT: float = 340.0
const SNORT_TIME: float = 0.7
const CHARGE_SPEED: float = 600.0
## How far he runs past the player before he falls over his own feet.
const TRIP: float = 330.0
const DIZZY_TIME: float = 2.4
const HURT_TIME: float = 1.0
const FAREWELL_TIME: float = 1.8
## What he does with full, less and little health.
const PLANS: Array[Array] = [
	[State.CROUCHING, State.CROUCHING, State.DIZZY],
	[State.SNORTING, State.CROUCHING, State.SNORTING],
	[State.CROUCHING, State.CROUCHING, State.SNORTING],
]

var state: State
var time: float
var health: int
## Which way he looks: -1 or 1.
var facing: float
var _turn: int
var _from: float
var _to: float
var _arena: Rect2


func reset() -> void:
	state = State.ABOVE
	time = 0.0
	health = HEALTH
	facing = -1.0
	_turn = 0
	_arena = Playfield.to_pixels(spec.cells)
	_from = _arena.position.x + _arena.size.x * 0.68
	_to = _from
	_place(_from, 1100.0)


func step(player: PlayerProbe, delta: float) -> void:
	# He gets angrier with every hit. The period is his pace in percent.
	time += delta * (spec.period * 0.01 + 0.1 * (HEALTH - health) if is_attacking() else 1.0)
	match state:
		State.ABOVE:
			if player.feet.x > _arena.position.x + spec.reach:
				_enter(State.DROPPING)
		State.DROPPING:
			var share: float = minf(time / DROP_TIME, 1.0)
			_place(_from, 1100.0 * (1.0 - share * share))
			if share == 1.0:
				_enter(State.THINKING)
				event = &"boss_land"
		State.THINKING:
			facing = 1.0 if player.feet.x > rect.get_center().x else -1.0
			if time >= THINK_TIME:
				var plan: Array = PLANS[HEALTH - health]
				_enter(plan[_turn % plan.size()] as State)
				_turn += 1
				if state != State.CROUCHING:
					event = &"boss_dizzy" if state == State.DIZZY else &"boss_snort"
		State.CROUCHING:
			if time >= CROUCH_TIME:
				_from = rect.get_center().x
				_to = _keep_inside(player.feet.x)
				_enter(State.LEAPING)
				event = &"boss_leap"
		State.LEAPING:
			var share: float = minf(time / LEAP_TIME, 1.0)
			_place(lerpf(_from, _to, share), 4.0 * LEAP_HEIGHT * share * (1.0 - share))
			if share == 1.0:
				_enter(State.THINKING)
				event = &"boss_land"
		State.SNORTING:
			if time >= SNORT_TIME:
				_enter(State.CHARGING)
		State.CHARGING:
			var x: float = rect.get_center().x + facing * CHARGE_SPEED * (spec.period * 0.01) * delta
			_place(_keep_inside(x), 0.0)
			# He trips when he has run past the player, or hits the wall.
			if x != _keep_inside(x) or (x - player.feet.x) * facing > TRIP:
				_enter(State.DIZZY)
				event = &"boss_crash"
		State.DIZZY:
			if time >= DIZZY_TIME:
				_enter(State.THINKING)
		State.HURT:
			if time >= HURT_TIME:
				_enter(State.THINKING)
		State.BEATEN:
			if time >= FAREWELL_TIME and time - delta < FAREWELL_TIME:
				event = &"rift_won"


func is_attacking() -> bool:
	return state >= State.THINKING and state <= State.CHARGING


func copy_state(from: PieceModel) -> void:
	var other: BossModel = from
	state = other.state
	time = other.time
	health = other.health
	facing = other.facing
	rect = other.rect
	_turn = other._turn
	_from = other._from
	_to = other._to


func overlaps(player: Rect2) -> bool:
	return state != State.ABOVE and state != State.HURT and state != State.BEATEN \
			and rect.grow_individual(-INSET.x, -INSET.y if state != State.DIZZY else 0.0, -INSET.x, 0.0).intersects(player)


func touch(player: PlayerProbe) -> Contact:
	if state != State.DIZZY:
		return Contact.KILL
	if player.velocity.y <= 0.0 or player.feet.y > rect.position.y + STOMP_DEPTH:
		# Dizzy as he is, he hurts nobody.
		return Contact.NONE
	health -= 1
	_turn = 0
	_enter(State.BEATEN if health == 0 else State.HURT)
	event = &"boss_down" if health == 0 else &"boss_hurt"
	return Contact.BOUNCE


func get_bounce_speed() -> float:
	return STOMP_SPEED


## Towards the wider side of the arena, so that nobody lands on him again.
func get_kick() -> float:
	return KICK if rect.get_center().x < _arena.get_center().x else -KICK


func get_state_key() -> int:
	return (health * 10 + state) * 100000 + int(rect.position.x / 40.0) * 100 + int(time * 8.0)


func _keep_inside(x: float) -> float:
	return clampf(x, _arena.position.x + SIZE.x * 0.5, _arena.end.x - SIZE.x * 0.5)


func _place(x: float, height: float) -> void:
	rect = Rect2(x - SIZE.x * 0.5, _arena.end.y - SIZE.y - height, SIZE.x, SIZE.y)


func _enter(next: State) -> void:
	state = next
	time = 0.0
	if state == State.DIZZY:
		rect = Rect2(rect.position.x, _arena.end.y - DIZZY_HEIGHT, SIZE.x, DIZZY_HEIGHT)
	elif state >= State.DIZZY or state == State.THINKING:
		_place(rect.get_center().x, 0.0)

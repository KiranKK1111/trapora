class_name HeroAnimator
extends RefCounted
## Turns speed and situation into poses. Nothing is a recorded sequence, so steps always match the real movement and
## the controls never wait for a pose.
##
## The pose is built in layers. Standing, stepping, flying and swimming are blended by what the hero is doing. On top
## come the things a body adds by itself: it leans into a start and against a stop, sinks into a landing and comes
## back up, pushes off for a jump, flinches from a hit, and gets up after a new start. Head, arms and cloth follow late.

enum Mood { NORMAL, STARTLED, HAPPY, HURT }

## How large heroes are drawn in a level.
const SIZE: float = 1.06
const RUN_SPEED: float = 420.0
const WALK_SPEED: float = 200.0
## Part of a cycle in which a foot stays on the ground.
const RUN_STANCE: float = 0.34
const WALK_STANCE: float = 0.56
## How far a foot lands ahead of the body, and leaves the ground behind it.
const RUN_REACH: float = 25.0
const WALK_REACH: float = 15.0
const ANKLE: float = -4.0
const ARM: float = 21.5
const BLINK_TIME: float = 0.11
const CLOTH_STIFFNESS: float = 120.0
const CLOTH_DAMPING: float = 11.0
## A landing sinks in and comes back like a spring.
const SINK_STIFFNESS: float = 210.0
const SINK_DAMPING: float = 21.0
const SINK_DEPTH: float = 13.0
const PUSH_TIME: float = 0.13
const FLINCH_TIME: float = 0.38
const RISE_TIME: float = 0.5
## Seconds of standing still until the hero looks around.
const GLANCE_EVERY: float = 6.5

var pose := HeroPose.new()
var mood: Mood = Mood.NORMAL
var is_blinking: bool = false
## Swing of scarf, cape, hair and tail: 0 hangs down, 1 streams straight back.
var cloth: float = 0.0
var time: float = 0.0
## Goes through 0 to 1 once per cycle.
var stride: float = 0.0

var _still := HeroPose.new()
var _moving := HeroPose.new()
var _braking := HeroPose.new()
var _flying := HeroPose.new()
var _swimming := HeroPose.new()
var _ground := HeroPose.new()
var _other := HeroPose.new()
var _pace: float = 0.0
var _air: float = 0.0
var _rise: float = 0.0
var _rush: float = 0.0
var _wet: float = 0.0
## Goes round once per arm stroke.
var _paddle: float = 0.0
var _cloth_speed: float = 0.0
var _blink_in: float = 2.0
var _last_speed: float = 0.0
## Above 0 while the hero speeds up, below while it slows down.
var _drive: float = 0.0
var _was_on_floor: bool = true
var _sink: float = 0.0
var _sink_speed: float = 0.0
var _push: float = 0.0
var _flinch: float = 0.0
var _getting_up: float = 0.0
var _idle: float = 0.0
var _head_lag := Vector2.ZERO


## [param speed] is always positive forwards. [param climb] is the upward speed.
func advance(speed: float, climb: float, is_on_floor: bool, is_rushing: bool, is_cheering: bool, delta: float, is_swimming: bool = false) -> void:
	time += delta
	var run: float = clampf(inverse_lerp(WALK_SPEED * 0.6, RUN_SPEED * 0.8, speed), 0.0, 1.0)
	# A foot on the ground moves back exactly as fast as the hero moves ahead. Only a star rush is too fast for that.
	var cycle: float = 2.0 * lerpf(WALK_REACH, RUN_REACH, run) / lerpf(WALK_STANCE, RUN_STANCE, run) * SIZE
	stride = fposmod(stride + speed * delta / (cycle * maxf(speed / RUN_SPEED, 1.0)), 1.0)
	_pace = _approach(_pace, clampf(speed / 50.0, 0.0, 1.0), 16.0, delta)
	_air = _approach(_air, 0.0 if is_on_floor else 1.0, 26.0 if is_on_floor else 20.0, delta)
	_rise = _approach(_rise, clampf(climb / 520.0, -1.0, 1.0), 14.0, delta)
	_rush = _approach(_rush, 1.0 if is_rushing else 0.0, 10.0, delta)
	_wet = _approach(_wet, 1.0 if is_swimming else 0.0, 9.0, delta)
	_paddle += delta * lerpf(3.4, 7.6, clampf(absf(speed) / 300.0, 0.0, 1.0))
	_feel_weight(speed, climb, is_on_floor, is_swimming, delta)
	if _flinch > 0.0:
		mood = Mood.HURT
	elif is_cheering or is_rushing:
		mood = Mood.HAPPY
	else:
		mood = Mood.STARTLED if not is_on_floor and climb < -420.0 else Mood.NORMAL
	_swing_cloth(speed, climb, delta)
	_blink(delta)
	if is_cheering:
		_cheer(_still)
	else:
		_stand(_still)
	_step(_moving, run)
	_brake(_braking)
	_fly(_flying)
	_ground.blend(_still, _moving, 0.0 if is_cheering else _pace)
	_ground.blend(_ground, _braking, 0.0 if is_cheering else _pace * clampf(-_drive * 2.2 - 0.5, 0.0, 1.0) * (1.0 - _rush))
	_settle(_ground)
	pose.blend(_ground, _flying, 0.0 if is_cheering else _air)
	if _wet > 0.01 and not is_cheering:
		_swim(_swimming, clampf(speed / 280.0, 0.0, 1.0))
		pose.blend(pose, _swimming, _wet)
	_react()


## A hit that the hero survives: the body jerks back and the arms come up.
func flinch() -> void:
	_flinch = FLINCH_TIME


## After a new start the hero gets up from one knee.
func get_up() -> void:
	_getting_up = RISE_TIME
	_sink = 0.0
	_sink_speed = 0.0
	_push = 0.0
	_flinch = 0.0
	_was_on_floor = true


## Somebody has got hold of the hero. [param vigor] is 1 for a wild fight and 0 for a body without will, hanging or
## lying as it fell. Below 0 nothing moves.
func struggle(vigor: float, delta: float) -> void:
	if vigor < 0.0:
		return
	time += delta
	mood = Mood.STARTLED if vigor > 0.3 else Mood.HURT
	is_blinking = false
	_swing_cloth(-120.0 * sin(time * 11.0) * vigor, 0.0, delta)
	var caught: HeroPose = _other
	var beat: float = time * 17.0
	var limp := Vector2(3.0 * sin(time * 1.3), 0.0) * (1.0 - vigor) * 0.3
	caught.hip = Vector2(1.5 * sin(beat * 0.5) * vigor, HeroPose.HIP_Y)
	caught.shoulder = Vector2(-2.2 * sin(beat * 0.5) * vigor + 1.5 * (1.0 - vigor), HeroPose.SHOULDER_Y + 1.5 * (1.0 - vigor))
	caught.head = Vector2(-3.0 * sin(beat * 0.5 + 0.5) * vigor + 4.5 * (1.0 - vigor), HeroPose.HEAD_Y + 3.0 * (1.0 - vigor))
	caught.head_tilt = 0.22 * sin(beat * 0.5) * vigor + 0.5 * (1.0 - vigor)
	for side: int in 2:
		var turn: float = beat + side * PI
		var kick := Vector2(-4.0 + side * 8.0 + 11.0 * sin(turn), -7.0 - 10.0 * maxf(cos(turn), 0.0))
		var wave := Vector2(13.0 - side * 26.0 + 6.0 * cos(turn), -9.0 + 12.0 * sin(turn * 0.9))
		caught.feet[side] = (Vector2(-3.5 + side * 7.0, -2.5) + limp).lerp(kick, vigor)
		caught.toes[side] = lerpf(1.1, 0.5 * sin(turn), vigor)
		caught.hands[side] = _from_shoulder(caught, side, Vector2(1.5 - side * 3.0, ARM - 1.0) + limp).lerp(_from_shoulder(caught, side, wave), vigor)
	pose.blend(pose, caught, 1.0 - exp(-delta * 22.0))


## What the weight of the body does: it leans, sinks into landings and pushes off.
func _feel_weight(speed: float, climb: float, is_on_floor: bool, is_swimming: bool, delta: float) -> void:
	var step: float = minf(delta, 1.0 / 30.0)
	var gain: float = (speed - _last_speed) / maxf(delta, 0.001)
	_last_speed = speed
	_drive = _approach(_drive, clampf(gain / 2600.0, -1.0, 1.0) if is_on_floor else 0.0, 9.0, delta)
	if is_on_floor and not _was_on_floor and not is_swimming:
		# The faster the fall, the deeper the knees give.
		_sink_speed += clampf(-_rise * 1.5 + 0.35, 0.3, 1.25) * 16.0
	if not is_on_floor and _was_on_floor and climb > 120.0 and not is_swimming:
		_push = PUSH_TIME
	_was_on_floor = is_on_floor
	_sink_speed += (-_sink * SINK_STIFFNESS - _sink_speed * SINK_DAMPING) * step
	_sink = clampf(_sink + _sink_speed * step, -0.25, 1.2)
	_push = maxf(_push - delta, 0.0)
	_flinch = maxf(_flinch - delta, 0.0)
	_getting_up = maxf(_getting_up - delta, 0.0)
	_idle = _idle + delta if is_on_floor and speed < 8.0 else 0.0
	# The head arrives a moment after the body.
	var wanted := Vector2(-_drive * 2.6, _sink * 2.0)
	_head_lag = _head_lag.lerp(wanted, 1.0 - exp(-delta * 13.0))


func _from_shoulder(of: HeroPose, side: int, offset: Vector2) -> Vector2:
	return of.shoulder + Vector2(3.6 - side * 7.6, 3.0) + offset


func _stand(to: HeroPose) -> void:
	var breath: float = sin(time * 1.9)
	# The weight wanders from one leg to the other.
	var weight: float = sin(time * 0.55) * 1.1
	var glance: float = smoothstep(0.0, 0.5, fposmod(_idle, GLANCE_EVERY) - GLANCE_EVERY + 1.9) * (1.0 - smoothstep(1.3, 1.8, fposmod(_idle, GLANCE_EVERY) - GLANCE_EVERY + 1.9))
	to.hip = Vector2(weight, HeroPose.HIP_Y + breath * 0.3 + absf(weight) * 0.4)
	to.shoulder = Vector2(weight * 0.35 + 0.6, HeroPose.SHOULDER_Y + breath * 0.9)
	to.head = Vector2(weight * 0.3 + 1.6 - glance * 2.2, HeroPose.HEAD_Y + breath * 1.0)
	to.head_tilt = 0.03 * sin(time * 0.7) - glance * 0.16
	to.feet = [Vector2(-5.0, ANKLE), Vector2(4.5, ANKLE)]
	to.toes = [0.0, 0.0]
	for side: int in 2:
		to.hands[side] = _from_shoulder(to, side, Vector2(2.2 - side * 3.6 + 0.6 * sin(time * 1.1 + side * 2.0), ARM - 0.6))


func _step(to: HeroPose, run: float) -> void:
	var stance: float = lerpf(WALK_STANCE, RUN_STANCE, run)
	var reach: float = lerpf(WALK_REACH, RUN_REACH, run)
	var lift: float = lerpf(5.0, 17.0, run)
	# The body is lowest when a leg takes the weight and highest between two steps.
	var bob: float = cos((stride * 2.0 - 0.2) * TAU) * lerpf(1.0, 3.0, run)
	var lean: float = lerpf(1.6, 7.5, run) + _rush * 4.0 + _drive * 3.5
	# Shoulders turn against the hips.
	var twist: float = cos(stride * TAU) * lerpf(0.5, 1.4, run)
	to.hip = Vector2(-lean * 0.15, HeroPose.HIP_Y + bob + 1.6 * run)
	to.shoulder = Vector2(lean * 0.85 + twist, HeroPose.SHOULDER_Y + bob * 1.1 + 2.4 * run)
	to.head = Vector2(lean * 1.25 + 1.2, HeroPose.HEAD_Y + bob * 0.85 + 3.2 * run)
	to.head_tilt = 0.07 * run + 0.02 * cos(stride * 2.0 * TAU)
	for side: int in 2:
		var phase: float = fposmod(stride + side * 0.5, 1.0)
		to.feet[side] = _get_foot(phase, stance, reach, lift, run)
		to.toes[side] = _get_toe(phase, stance, run)
		# Arms swing against the legs: long and loose when walking, with bent elbows when running.
		var ahead: float = 0.5 - 0.5 * cos((stride + side * 0.5) * TAU)
		var angle: float = lerpf(-0.5, 0.55, ahead)
		var loose := Vector2(sin(angle), cos(angle)) * (ARM - 0.5)
		var bent: Vector2 = Vector2(-9.5, 9.0).lerp(Vector2(11.5, -3.5), ahead) + Vector2(0.0, 5.0 * sin(ahead * PI))
		to.hands[side] = _from_shoulder(to, side, loose.lerp(bent, run))
		to.hands[side] = to.hands[side].lerp(_from_shoulder(to, side, Vector2(-17.0 - side * 3.0, 3.0 + 1.5 * sin(time * 30.0 + side))), _rush)


## Stopping from a run: the heels dig in, the body leans back, and the arms go out for balance.
func _brake(to: HeroPose) -> void:
	to.hip = Vector2(-6.0, HeroPose.HIP_Y + 6.0)
	to.shoulder = Vector2(-9.5, HeroPose.SHOULDER_Y + 8.0)
	to.head = Vector2(-8.5, HeroPose.HEAD_Y + 9.0)
	to.head_tilt = 0.08
	to.feet = [Vector2(15.0, ANKLE), Vector2(3.0, ANKLE)]
	to.toes = [-0.45, -0.2]
	to.hands = [_from_shoulder(to, 0, Vector2(13.0, 7.0)), _from_shoulder(to, 1, Vector2(-11.0, 11.0))]


## In the first part of the cycle the foot is pushed back on the ground, then it swings forward through the air.
func _get_foot(phase: float, stance: float, reach: float, lift: float, run: float) -> Vector2:
	if phase < stance:
		return Vector2(lerpf(reach, -reach, phase / stance), ANKLE)
	var swing: float = (phase - stance) / (1.0 - stance)
	var x: float = lerpf(-reach, reach, smoothstep(0.0, 1.0, swing)) - sin(swing * PI) * 4.0 * run
	# The heel kicks up behind first, then the knee leads.
	var height: float = sin(pow(swing, 0.75) * PI) * lift
	return Vector2(x, ANKLE - height)


func _get_toe(phase: float, stance: float, run: float) -> float:
	if phase < stance:
		var share: float = phase / stance
		return lerpf(-0.35, 0.0, minf(share * 5.0, 1.0)) if share < 0.2 else maxf(share - 0.65, 0.0) * 1.7
	var swing: float = (phase - stance) / (1.0 - stance)
	return lerpf(0.7 + 0.7 * run, -0.35, smoothstep(0.1, 0.9, swing))


## Pushing off with straight legs, rising with one knee and one arm up, drawing the legs in at the top, and reaching
## down for the ground with the arms out.
func _fly(to: HeroPose) -> void:
	var fall: float = clampf(0.5 - _rise * 0.9, 0.0, 1.0)
	var top: float = 1.0 - clampf(absf(_rise) * 2.2, 0.0, 1.0)
	var flutter: float = sin(time * 19.0) * 1.6 * fall
	to.hip = Vector2(-1.0, HeroPose.HIP_Y - 1.0)
	to.shoulder = Vector2(lerpf(3.0, 0.5, fall), HeroPose.SHOULDER_Y - 1.5)
	to.head = Vector2(lerpf(4.6, 2.0, fall), HeroPose.HEAD_Y - 1.5)
	to.head_tilt = lerpf(-0.12, 0.12, fall)
	to.feet[0] = Vector2(-10.0, -8.0).lerp(Vector2(-6.0, -4.0), fall).lerp(Vector2(-5.0, -14.0), top * 0.7)
	to.feet[1] = Vector2(9.0, -19.0).lerp(Vector2(8.0, -7.0), fall).lerp(Vector2(7.0, -17.0), top * 0.7)
	to.toes[0] = lerpf(1.1, 0.5, fall)
	to.toes[1] = lerpf(0.25, 0.3, fall)
	to.hands[0] = _from_shoulder(to, 0, Vector2(11.0, -13.0).lerp(Vector2(14.0, -6.0 - flutter), fall).lerp(Vector2(11.0, 3.0), top * 0.6))
	to.hands[1] = _from_shoulder(to, 1, Vector2(-9.0, 12.0).lerp(Vector2(-13.0, -4.0 + flutter), fall).lerp(Vector2(-9.0, 6.0), top * 0.6))
	# Both legs push the ground away, and the arms are thrown up.
	var push: float = _push / PUSH_TIME
	to.feet[0] = to.feet[0].lerp(Vector2(-6.0, -1.5), push)
	to.feet[1] = to.feet[1].lerp(Vector2(-0.5, -2.5), push)
	to.toes[0] = lerpf(to.toes[0], 1.3, push)
	to.toes[1] = lerpf(to.toes[1], 1.3, push)
	for side: int in 2:
		to.hands[side] = to.hands[side].lerp(_from_shoulder(to, side, Vector2(8.0 - side * 3.0, -9.0)), push * 0.7)
		to.hands[side] = to.hands[side].lerp(_from_shoulder(to, side, Vector2(-17.0 - side * 3.0, 3.0)), _rush)


## The knees take the weight of a landing. Feet stay where they are, so the legs bend by themselves.
func _settle(to: HeroPose) -> void:
	var deep: float = _sink * SINK_DEPTH
	to.hip += Vector2(-0.18, 1.0) * deep
	to.shoulder += Vector2(0.22, 1.18) * deep
	to.head += Vector2(0.3, 1.25) * deep
	for side: int in 2:
		to.hands[side] += Vector2(-0.1 + side * 0.25, 1.3) * deep


## What happens to the hero whatever it is doing: a late head, a flinch, getting up.
func _react() -> void:
	pose.head += _head_lag
	pose.head_tilt += _head_lag.x * 0.02
	if _flinch > 0.0:
		var jerk: float = sin(_flinch / FLINCH_TIME * PI) * minf(_flinch / FLINCH_TIME * 3.0, 1.0)
		pose.shoulder.x -= 4.5 * jerk
		pose.head += Vector2(-7.0, 1.0) * jerk
		pose.head_tilt -= 0.32 * jerk
		for side: int in 2:
			pose.hands[side] = pose.hands[side].lerp(_from_shoulder(pose, side, Vector2(9.0 - side * 3.0, -3.0 - side * 2.0)), jerk)
	if _getting_up > 0.0:
		var down: float = smoothstep(0.0, 1.0, _getting_up / RISE_TIME)
		var kneeling: HeroPose = _other
		kneeling.hip = Vector2(-2.0, -21.0)
		kneeling.shoulder = Vector2(5.0, -40.0)
		kneeling.head = Vector2(9.5, -49.5)
		kneeling.head_tilt = 0.3
		kneeling.feet = [Vector2(-13.0, -3.0), Vector2(8.0, ANKLE)]
		kneeling.toes = [1.3, 0.0]
		kneeling.hands = [Vector2(12.0, -22.0), Vector2(1.0, -7.0)]
		pose.blend(pose, kneeling, down)
		if down > 0.5:
			mood = Mood.HURT


## Treading water with calm arms, or a crawl: the body leans into the water, the arms go round, and the legs kick.
func _swim(to: HeroPose, pace: float) -> void:
	var lean: float = lerpf(0.12 + 0.05 * sin(time * 1.9), 1.2, pace) - _rise * 0.42 * lerpf(0.2, 1.0, pace)
	var ahead := Vector2(sin(lean), -cos(lean))
	var side_way := Vector2(-ahead.y, ahead.x)
	var center := Vector2(0.0, -40.0 + 1.6 * sin(time * 2.2))
	to.hip = center - ahead * 9.0
	to.shoulder = center + ahead * 12.0 + side_way * 0.8 * sin(_paddle)
	# The eyes stay on where the swimmer goes.
	var gaze: float = lean * 0.72
	to.head = to.shoulder + Vector2(sin(gaze), -cos(gaze)) * 11.5
	to.head_tilt = -lean * 0.08
	for side: int in 2:
		var kick: float = sin(_paddle * lerpf(1.3, 1.9, pace) + side * PI)
		to.feet[side] = to.hip - ahead * lerpf(29.0, 32.0, pace) + side_way * kick * lerpf(7.0, 9.0, pace) + Vector2(0.0, -2.5 * absf(kick) * (1.0 - pace))
		to.toes[side] = lerpf(0.75, 1.75, pace) + 0.3 * kick
		var turn: float = _paddle + side * PI
		var crawl: Vector2 = to.shoulder + ahead * cos(turn) * 21.0 + side_way * (sin(turn) * 14.0 + 2.0)
		var wave: float = sin(_paddle + side * 0.4)
		var tread: Vector2 = to.shoulder + Vector2((16.0 - side * 32.0) * (0.8 + 0.2 * wave), 9.0 + 5.0 * cos(_paddle))
		to.hands[side] = tread.lerp(crawl, smoothstep(0.1, 0.6, pace))


## Both arms up, and a little bounce on the toes.
func _cheer(to: HeroPose) -> void:
	var hop: float = maxf(sin(time * 5.2), 0.0)
	var up: float = hop * 7.0
	to.hip = Vector2(0.0, HeroPose.HIP_Y - up)
	to.shoulder = Vector2(0.5, HeroPose.SHOULDER_Y - up)
	to.head = Vector2(1.0, HeroPose.HEAD_Y - up)
	to.head_tilt = -0.12
	to.feet = [Vector2(-5.5, ANKLE - up * 0.8), Vector2(5.5, ANKLE - up * 0.7)]
	to.toes = [hop * 0.8, hop * 0.8]
	to.hands = [_from_shoulder(to, 0, Vector2(9.0, -17.0 - hop * 2.0)), _from_shoulder(to, 1, Vector2(-7.0, -18.0 - hop * 2.0))]


## A damped spring, so cloth trails behind and settles.
func _swing_cloth(speed: float, climb: float, delta: float) -> void:
	var step: float = minf(delta, 1.0 / 30.0)
	var rest: float = clampf(speed / RUN_SPEED * 0.95 - climb / 1500.0, -0.5, 1.45) + 0.05 * sin(time * 2.1)
	# Water carries cloth and hair.
	rest = lerpf(rest, 0.62 + 0.24 * sin(time * 1.7), _wet)
	_cloth_speed += ((rest - cloth) * CLOTH_STIFFNESS - _cloth_speed * CLOTH_DAMPING) * step
	cloth += _cloth_speed * step


func _blink(delta: float) -> void:
	_blink_in -= delta
	if _blink_in < -BLINK_TIME:
		_blink_in = randf_range(1.4, 4.2)
	is_blinking = _blink_in < 0.0


func _approach(value: float, target: float, rate: float, delta: float) -> float:
	return lerpf(value, target, 1.0 - exp(-delta * rate))

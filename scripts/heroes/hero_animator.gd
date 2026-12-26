class_name HeroAnimator
extends RefCounted
## Turns speed and situation into poses. Nothing is a recorded sequence, so the steps always match the real movement.

enum Mood { NORMAL, STARTLED, HAPPY }

## How large heroes are drawn in a level.
const SIZE: float = 1.06
const RUN_SPEED: float = 420.0
const WALK_SPEED: float = 200.0
## Part of a cycle in which a foot stays on the ground.
const RUN_STANCE: float = 0.25
const WALK_STANCE: float = 0.5
## How far a foot lands ahead of the body, and leaves the ground behind it.
const RUN_REACH: float = 20.0
const WALK_REACH: float = 14.0
const BLINK_TIME: float = 0.11
const CLOTH_STIFFNESS: float = 120.0
const CLOTH_DAMPING: float = 11.0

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
var _flying := HeroPose.new()
var _swimming := HeroPose.new()
var _ground := HeroPose.new()
var _pace: float = 0.0
var _air: float = 0.0
var _rise: float = 0.0
var _rush: float = 0.0
var _wet: float = 0.0
## Goes round once per arm stroke.
var _paddle: float = 0.0
var _cloth_speed: float = 0.0
var _blink_in: float = 2.0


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
	mood = Mood.HAPPY if is_cheering or is_rushing else Mood.STARTLED if not is_on_floor and climb < -420.0 else Mood.NORMAL
	_wet = _approach(_wet, 1.0 if is_swimming else 0.0, 9.0, delta)
	_paddle += delta * lerpf(3.4, 7.6, clampf(absf(speed) / 300.0, 0.0, 1.0))
	_swing_cloth(speed, climb, delta)
	_blink(delta)
	if is_cheering:
		_cheer(_still)
	else:
		_stand(_still)
	_step(_moving, run)
	_fly(_flying)
	_ground.blend(_still, _moving, 0.0 if is_cheering else _pace)
	pose.blend(_ground, _flying, 0.0 if is_cheering else _air)
	if _wet > 0.01 and not is_cheering:
		_swim(_swimming, clampf(speed / 280.0, 0.0, 1.0))
		pose.blend(pose, _swimming, _wet)


func _stand(to: HeroPose) -> void:
	var breath: float = sin(time * 2.4)
	to.hip = Vector2(0.0, HeroPose.HIP_Y + breath * 0.4)
	to.shoulder = Vector2(0.0, HeroPose.SHOULDER_Y + breath * 0.9)
	to.head = Vector2(1.0, HeroPose.HEAD_Y + breath * 1.2)
	to.head_tilt = 0.05 * sin(time * 0.9)
	to.feet = [Vector2(-5.5, -4.0), Vector2(5.5, -4.0)]
	to.toes = [0.0, 0.0]
	to.hands = [Vector2(9.0, -26.0 + breath), Vector2(-4.0, -25.5 + breath)]


func _step(to: HeroPose, run: float) -> void:
	var stance: float = lerpf(WALK_STANCE, RUN_STANCE, run)
	var reach: float = lerpf(WALK_REACH, RUN_REACH, run)
	var lift: float = lerpf(6.0, 17.0, run)
	for side: int in 2:
		var phase: float = fposmod(stride + side * 0.5, 1.0)
		to.feet[side] = _get_foot(phase, stance, reach, lift, run)
		to.toes[side] = _get_toe(phase, stance, run)
		# Arms swing against the legs, with bent elbows when running.
		var swing: float = cos((stride + side * 0.5) * TAU)
		var ahead: float = 0.5 - swing * 0.5
		var back := Vector2(lerpf(-9.0, -13.0, run), lerpf(17.0, 10.0, run))
		var front := Vector2(lerpf(9.5, 16.0, run), lerpf(16.0, -3.0, run))
		var low := Vector2(0.0, lerpf(2.5, 5.0, run) * sin(ahead * PI))
		to.hands[side] = Vector2(3.0 - side * 5.0, HeroPose.SHOULDER_Y + 2.0) + back.lerp(front, ahead) + low
		to.hands[side] = to.hands[side].lerp(Vector2(-19.0 - side * 3.0, HeroPose.SHOULDER_Y + 4.0 + 1.5 * sin(time * 30.0 + side)), _rush)
	# The body is lowest just after a foot lands and highest between two steps.
	var bob: float = cos((stride * 2.0 - 0.22) * TAU) * lerpf(1.2, 2.8, run)
	var lean: float = lerpf(1.5, 6.5, run) + _rush * 4.0
	to.hip = Vector2(-lean * 0.15, HeroPose.HIP_Y + bob - run)
	to.shoulder = Vector2(lean * 0.75, HeroPose.SHOULDER_Y + bob * 1.1 + run)
	to.head = Vector2(lean * 1.15 + 1.0, HeroPose.HEAD_Y + bob * 0.8 + run * 1.5)
	to.head_tilt = 0.06 * run + 0.02 * cos(stride * 2.0 * TAU)


## In the first part of the cycle the foot is pushed back on the ground, then it swings forward through the air.
func _get_foot(phase: float, stance: float, reach: float, lift: float, run: float) -> Vector2:
	if phase < stance:
		return Vector2(lerpf(reach, -reach, phase / stance), -4.0)
	var swing: float = (phase - stance) / (1.0 - stance)
	var x: float = lerpf(-reach, reach, smoothstep(0.0, 1.0, swing)) - sin(swing * PI) * 3.0 * run
	# The heel kicks up behind first, then the knee leads.
	var height: float = sin(pow(swing, 0.8) * PI) * lift
	return Vector2(x, -4.0 - height)


func _get_toe(phase: float, stance: float, run: float) -> float:
	if phase < stance:
		var share: float = phase / stance
		return lerpf(-0.35, 0.0, minf(share * 5.0, 1.0)) if share < 0.2 else maxf(share - 0.65, 0.0) * 1.7
	var swing: float = (phase - stance) / (1.0 - stance)
	return lerpf(0.7 + 0.6 * run, -0.35, smoothstep(0.1, 0.9, swing))


## Rising: one knee up and a fist ahead. Falling: arms and legs spread to catch the landing.
func _fly(to: HeroPose) -> void:
	var fall: float = clampf(0.5 - _rise * 0.9, 0.0, 1.0)
	var flutter: float = sin(time * 22.0) * 2.4 * fall
	to.hip = Vector2(-1.0, HeroPose.HIP_Y - 1.0)
	to.shoulder = Vector2(lerpf(3.5, 0.5, fall), HeroPose.SHOULDER_Y - 1.0)
	to.head = Vector2(lerpf(5.0, 2.0, fall), HeroPose.HEAD_Y - 1.0)
	to.head_tilt = lerpf(-0.14, 0.12, fall)
	to.feet[0] = Vector2(-13.0, -11.0).lerp(Vector2(-9.0, -5.0), fall)
	to.feet[1] = Vector2(9.0, -14.0).lerp(Vector2(10.0, -9.0), fall)
	to.toes[0] = lerpf(1.1, 0.5, fall)
	to.toes[1] = lerpf(0.25, -0.15, fall)
	to.hands[0] = Vector2(19.0, -61.0).lerp(Vector2(21.0, -52.0 - flutter), fall)
	to.hands[1] = Vector2(-16.0, -33.0).lerp(Vector2(-20.0, -53.0 + flutter), fall)
	for side: int in 2:
		to.hands[side] = to.hands[side].lerp(Vector2(-19.0 - side * 3.0, HeroPose.SHOULDER_Y + 2.0), _rush)


## Treading water with calm arms, or a crawl: the body leans into the water, the arms go round, and the legs kick.
func _swim(to: HeroPose, pace: float) -> void:
	var lean: float = lerpf(0.12 + 0.05 * sin(time * 1.9), 1.2, pace) - _rise * 0.42 * lerpf(0.2, 1.0, pace)
	var ahead := Vector2(sin(lean), -cos(lean))
	var side_way := Vector2(-ahead.y, ahead.x)
	var center := Vector2(0.0, -33.0 + 1.6 * sin(time * 2.2))
	to.hip = center - ahead * 8.0
	to.shoulder = center + ahead * 10.5 + side_way * 0.8 * sin(_paddle)
	# The eyes stay on where the swimmer goes.
	var gaze: float = lean * 0.72
	to.head = to.shoulder + Vector2(sin(gaze), -cos(gaze)) * 17.0
	to.head_tilt = -lean * 0.08
	for side: int in 2:
		var kick: float = sin(_paddle * lerpf(1.3, 1.9, pace) + side * PI)
		to.feet[side] = to.hip - ahead * lerpf(21.0, 23.0, pace) + side_way * kick * lerpf(6.0, 7.5, pace) + Vector2(0.0, -2.0 * absf(kick) * (1.0 - pace))
		to.toes[side] = lerpf(0.75, 1.75, pace) + 0.3 * kick
		var turn: float = _paddle + side * PI
		var crawl: Vector2 = to.shoulder + ahead * cos(turn) * 19.0 + side_way * (sin(turn) * 13.0 + 2.0)
		var wave: float = sin(_paddle + side * 0.4)
		var tread: Vector2 = to.shoulder + Vector2((17.0 - side * 34.0) * (0.8 + 0.2 * wave), 8.0 + 5.0 * cos(_paddle))
		to.hands[side] = tread.lerp(crawl, smoothstep(0.1, 0.6, pace))


func _cheer(to: HeroPose) -> void:
	var hop: float = absf(sin(time * 7.0))
	to.hip = Vector2(0.0, HeroPose.HIP_Y - hop * 13.0)
	to.shoulder = Vector2(0.0, HeroPose.SHOULDER_Y - hop * 13.0)
	to.head = Vector2(0.0, HeroPose.HEAD_Y - hop * 13.0)
	to.head_tilt = 0.12 * sin(time * 7.0)
	to.feet = [Vector2(-7.0, -4.0 - hop * 12.0), Vector2(7.0, -4.0 - hop * 10.0)]
	to.toes = [hop * 0.6, hop * 0.6]
	to.hands = [Vector2(22.0, -62.0 - hop * 12.0), Vector2(-22.0, -60.0 - hop * 12.0)]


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

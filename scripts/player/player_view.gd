class_name PlayerView
extends Node2D
## Draws Pip, a small seed spirit, and animates the body from the player's state and velocity.
##
## Poses are computed instead of keyed, so running speed, lean and the sprout always match the actual movement.

const BODY_RADII := Vector2(20.0, 20.5)
const BODY_CENTER_Y: float = -24.5
const BODY_LIGHT := Color("fff6e0")
const BODY_SHADE := Color("d9a98c")
const OUTLINE := Color("3a2447")
const OUTLINE_WIDTH: float = 2.6
const FOOT := Color("a8685c")
const EYE := Color("241b33")
const CHEEK := Color("f58a7a")
const STEM := Color("3f9a78")
const LEAF := Color("7ff0b4")
const LEAF_SHADE := Color("3fc08e")

const STRIDE_LENGTH: float = 95.0
const MAX_LEAN: float = 0.16
const TURN_SPEED: float = 20.0
const RECOVER_TIME: float = 0.2
const POP_TIME: float = 0.12
const SPROUT_STIFFNESS: float = 210.0
const SPROUT_DAMPING: float = 13.0
const SPROUT_DRAG: float = 0.0011
const BLINK_TIME: float = 0.12
## Effects of food blink for the last seconds.
const WARNING_TIME: float = 2.0

var _state := PlayerStateMachine.State.IDLE
var _facing: float = 1.0
## Where the face points, moving smoothly between -1 and 1.
var _look: float = 1.0
var _time: float = 0.0
var _stride: float = 0.0
var _lean: float = 0.0
var _sprout_angle: float = 0.0
var _sprout_speed: float = 0.0
var _blink_in: float = 2.0
var _tween: Tween

@onready var _player: PlayerController = get_parent()


func _ready() -> void:
	_player.state_changed.connect(_on_state_changed)
	_player.spawned.connect(_on_spawned)


func _process(delta: float) -> void:
	if not visible:
		return
	var speed: Vector2 = _player.velocity
	_time += delta
	_stride += absf(speed.x) * delta / STRIDE_LENGTH
	if absf(speed.x) > TURN_SPEED:
		_facing = signf(speed.x)
	_look = move_toward(_look, _facing, delta * 12.0)
	_lean = lerpf(_lean, clampf(speed.x / 420.0, -1.0, 1.0) * MAX_LEAN, 1.0 - exp(-delta * 14.0))
	_swing_sprout(speed, delta)
	_blink_in -= delta
	if _blink_in < -BLINK_TIME:
		_blink_in = randf_range(1.6, 4.5)
	queue_redraw()


func _draw() -> void:
	var on_ground: bool = _state != PlayerStateMachine.State.JUMP and _state != PlayerStateMachine.State.FALL
	var bob: float = _get_bob()
	_draw_star_light()
	if on_ground:
		draw_set_transform(Vector2.ZERO)
		draw_colored_polygon(OrganicShape.ellipse(Vector2(0.0, 1.0), Vector2(21.0, 4.0)), Color(0.02, 0.02, 0.08, 0.35))
	_draw_feet(on_ground)
	draw_set_transform(Vector2(0.0, bob), _lean)
	_draw_sprout()
	_draw_body()
	_draw_face()
	_draw_perks()


func _get_bob() -> float:
	match _state:
		PlayerStateMachine.State.WALK, PlayerStateMachine.State.RUN:
			return -absf(sin(_stride * TAU)) * 3.5
		PlayerStateMachine.State.VICTORY:
			return -absf(sin(_time * 9.0)) * 12.0
		_:
			return sin(_time * 2.6) * 0.9


func _draw_feet(on_ground: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var foot := Vector2(side * 8.0, -3.5)
		var tilt: float = 0.0
		if not on_ground:
			var rising: bool = _state == PlayerStateMachine.State.JUMP
			foot += Vector2(-_facing * (3.0 if rising else -2.0), -4.0 if rising else 2.0 + side * 1.5)
			tilt = _facing * (0.5 if rising else -0.25)
		elif _state == PlayerStateMachine.State.RUN or _state == PlayerStateMachine.State.WALK:
			var phase: float = _stride * TAU + (0.0 if side < 0.0 else PI)
			foot = Vector2(cos(phase) * 12.0 * _facing, -3.5 - maxf(sin(phase), 0.0) * 9.0)
			tilt = -maxf(sin(phase), 0.0) * 0.6 * _facing
		draw_set_transform(Vector2.ZERO)
		var shape: PackedVector2Array = OrganicShape.ellipse(foot, Vector2(7.5, 4.6), tilt, 16)
		_draw_contour(shape)
		draw_colored_polygon(shape, FOOT)


func _draw_body() -> void:
	var outline := PackedVector2Array()
	for index: int in 36:
		var direction := Vector2.from_angle(TAU * index / 36.0)
		# Slightly wider at the bottom, like a seed.
		outline.append(Vector2(direction.x * BODY_RADII.x * (1.0 + 0.09 * direction.y), BODY_CENTER_Y + direction.y * BODY_RADII.y))
	_draw_contour(outline)
	draw_polygon(outline, OrganicShape.vertical_gradient(outline, BODY_LIGHT, BODY_SHADE, BODY_CENTER_Y - 4.0, BODY_CENTER_Y + BODY_RADII.y + 6.0))
	draw_colored_polygon(OrganicShape.ellipse(Vector2(-7.0 * _look, BODY_CENTER_Y - 11.0), Vector2(6.0, 3.2), -0.5 * _look, 14), Color(1.0, 1.0, 1.0, 0.75))


func _draw_face() -> void:
	var center := Vector2(5.5 * _look, BODY_CENTER_Y + 1.0)
	var is_happy: bool = _state == PlayerStateMachine.State.VICTORY
	var is_startled: bool = _state == PlayerStateMachine.State.FALL
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = center + Vector2(side * 6.6, 0.0)
		if is_happy:
			draw_arc(eye + Vector2(0.0, 2.0), 4.0, PI * 1.1, PI * 1.9, 10, EYE, 2.6, true)
		else:
			var open: float = 0.12 if _blink_in < 0.0 else 1.0
			var radii: Vector2 = Vector2(3.5, 5.6) if is_startled else Vector2(3.2, 4.7)
			draw_colored_polygon(OrganicShape.ellipse(eye, radii * Vector2(1.0, open), 0.0, 16), EYE)
			if open == 1.0:
				draw_circle(eye + Vector2(1.0 * _look, -1.8), 1.3, Color.WHITE)
		draw_colored_polygon(OrganicShape.ellipse(center + Vector2(side * 11.0, 6.0), Vector2(3.0, 1.9), 0.0, 12), Color(CHEEK, 0.6))
	if is_startled:
		draw_colored_polygon(OrganicShape.ellipse(center + Vector2(0.0, 8.5), Vector2(2.2, 2.8), 0.0, 12), EYE)
	else:
		draw_arc(center + Vector2(0.0, 4.6), 3.0, PI * 0.2, PI * 0.8, 8, EYE, 1.8, true)


func _draw_sprout() -> void:
	var root := Vector2(0.0, BODY_CENTER_Y - BODY_RADII.y + 2.0)
	var tip: Vector2 = root + Vector2(0.0, -13.0).rotated(_sprout_angle)
	draw_colored_polygon(OrganicShape.tapered(root, root + Vector2(0.0, -7.0), tip, 4.0, 2.6, 5), STEM)
	for side: float in [-1.0, 1.0]:
		var angle: float = _sprout_angle * 1.5 + side * 0.42
		var leaf: PackedVector2Array = OrganicShape.ellipse(tip + Vector2(side * 9.5, -3.5).rotated(_sprout_angle * 1.5), Vector2(10.5, 5.0), -angle * 1.1 + _sprout_angle * 2.0, 18)
		_draw_contour(leaf)
		draw_colored_polygon(leaf, LEAF if side * _look > 0.0 else LEAF_SHADE)


## Rays behind the body while invincible. They blink before the time is up.
func _draw_star_light() -> void:
	var left: float = _player.star_time
	if left <= 0.0 or (left < WARNING_TIME and fmod(left, 0.24) < 0.1):
		return
	draw_set_transform(Vector2(0.0, BODY_CENTER_Y))
	for index: int in 10:
		var direction := Vector2.from_angle(TAU * index / 10.0 + _time * 1.8)
		var hue := Color.from_hsv(fposmod(_time * 0.6 + index * 0.1, 1.0), 0.45, 1.0, 0.75)
		draw_colored_polygon(OrganicShape.tapered(direction * 20.0, direction * 32.0, direction * (46.0 + 6.0 * sin(_time * 9.0 + index)), 15.0, 1.0, 3), hue)


func _draw_perks() -> void:
	draw_set_transform(Vector2(0.0, BODY_CENTER_Y))
	if _player.has_shield:
		var radius: float = 35.0 + sin(_time * 3.0) * 1.5
		draw_circle(Vector2.ZERO, radius, Color(0.55, 0.78, 1.0, 0.17), true, -1.0, true)
		draw_circle(Vector2.ZERO, radius, Color(0.75, 0.9, 1.0, 0.85), false, 2.6, true)
		draw_arc(Vector2.ZERO, radius - 6.0, PI * 1.08, PI * 1.45, 10, Color(1.0, 1.0, 1.0, 0.8), 3.4, true)
	if _player.float_time > WARNING_TIME or fmod(_player.float_time, 0.24) > 0.1:
		for index: int in 3:
			var angle: float = _time * 2.2 + TAU * index / 3.0
			var at := Vector2(cos(angle) * 32.0, sin(angle) * 11.0 - 6.0)
			draw_line(at, at + Vector2(0.0, 9.0), Color(1.0, 1.0, 1.0, 0.8), 1.6, true)
			for ray: int in 5:
				draw_line(at, at + Vector2.from_angle(-PI * 0.5 + (ray - 2) * 0.5) * 7.0, Color(1.0, 1.0, 1.0, 0.9), 1.6, true)
	self_modulate.a = 0.35 if fmod(_player.recovery_time, 0.16) > 0.08 else 1.0


## A dark edge keeps Pip visible against bright mist and glowing doors.
func _draw_contour(shape: PackedVector2Array) -> void:
	var closed: PackedVector2Array = shape.duplicate()
	closed.append(shape[0])
	draw_polyline(closed, OUTLINE, OUTLINE_WIDTH * 2.0, true)


## The sprout trails behind movement like a spring.
func _swing_sprout(speed: Vector2, delta: float) -> void:
	var step: float = minf(delta, 1.0 / 30.0)
	var rest: float = clampf(-speed.x * SPROUT_DRAG, -0.6, 0.6) + sin(_time * 1.7) * 0.05
	_sprout_speed += ((rest - _sprout_angle) * SPROUT_STIFFNESS - _sprout_speed * SPROUT_DAMPING) * step
	_sprout_angle += _sprout_speed * step


func _on_spawned() -> void:
	modulate = Color.WHITE
	_facing = 1.0
	_pop(Vector2(0.4, 0.4))


func _on_state_changed(state: PlayerStateMachine.State) -> void:
	_state = state
	match state:
		PlayerStateMachine.State.JUMP:
			_pop(Vector2(0.8, 1.22))
		PlayerStateMachine.State.LAND:
			_pop(Vector2(1.24, 0.76))
		PlayerStateMachine.State.VICTORY:
			_pop(Vector2(1.25, 1.25))
		PlayerStateMachine.State.DEAD:
			_restart_tween().set_parallel()
			_tween.tween_property(self, ^"scale", Vector2(1.5, 1.5), POP_TIME)
			_tween.tween_property(self, ^"modulate:a", 0.0, POP_TIME)


func _pop(from: Vector2) -> void:
	scale = from
	_restart_tween().tween_property(self, ^"scale", Vector2.ONE, RECOVER_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween

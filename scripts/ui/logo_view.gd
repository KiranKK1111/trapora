class_name LogoView
extends Control
## The game's name in thick glowing letters. The O is alive, and now and then a letter gives way, just like the ground.

signal letter_fell

const LETTERS: String = "TRAPORA"
const FACE_LETTER: int = 4
const SHADE := Color("2a1645")
const DEPTH := Color("9c3f5e")
const DEPTH_STEPS: int = 9
const FONT_SIZE: int = 262
const SPACING: float = 6.0
const DROP_IN_TIME: float = 0.55
const DROP_IN_STAGGER: float = 0.08
const FALL_DISTANCE: float = 1000.0
const SPARKS: int = 9
const FILL: Shader = preload("res://shaders/logo_fill.gdshader")

@export var font: Font

var _offsets: Array[Vector2] = []
var _angles: Array[float] = []
var _rng := RandomNumberGenerator.new()
var _timer := Timer.new()
var _tween: Tween
var _time: float = 0.0
var _look := Vector2.ZERO
var _wanted_look := Vector2.ZERO
var _look_time: float = 0.0
var _fill := Control.new()
var _face := Control.new()


func _ready() -> void:
	_offsets.resize(LETTERS.length())
	_angles.resize(LETTERS.length())
	add_child(_timer)
	_timer.one_shot = true
	_timer.timeout.connect(_trick)
	var paint := ShaderMaterial.new()
	paint.shader = FILL
	_fill.material = paint
	for layer: Control in [_fill, _face]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(layer)
	_fill.draw.connect(_draw_fill)
	_face.draw.connect(_draw_face)


## Drops the letters in and begins the occasional tricks.
func enter() -> void:
	_stop_tween()
	_tween = create_tween().set_parallel()
	for index: int in LETTERS.length():
		_angles[index] = 0.0
		_offsets[index] = Vector2(0.0, -600.0)
		_tween.tween_method(_move_letter.bind(index), Vector2(0.0, -600.0), Vector2.ZERO, DROP_IN_TIME) \
				.set_delay(index * DROP_IN_STAGGER).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_timer.start(3.4)


func leave() -> void:
	_timer.stop()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	_look_time -= delta
	if _look_time <= 0.0:
		_look_time = _rng.randf_range(0.7, 2.4)
		_wanted_look = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.7, 1.0))
	_look = _look.lerp(_wanted_look, 1.0 - exp(-delta * 11.0))
	queue_redraw()
	_fill.queue_redraw()
	_face.queue_redraw()


func _trick() -> void:
	var index: int = _rng.randi_range(0, LETTERS.length() - 1)
	var side: float = 1.0 if _rng.randf() < 0.5 else -1.0
	_stop_tween()
	_tween = create_tween()
	# It slips and hangs first, as a warning.
	_tween.tween_method(_turn_letter.bind(index), 0.0, side * 0.3, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(0.45)
	_tween.tween_callback(letter_fell.emit)
	_tween.tween_method(_move_letter.bind(index), Vector2.ZERO, Vector2(side * 60.0, FALL_DISTANCE), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_interval(0.7)
	_tween.tween_callback(_turn_letter.bind(0.0, index))
	_tween.tween_method(_move_letter.bind(index), Vector2(0.0, -600.0), Vector2.ZERO, DROP_IN_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_timer.start(_rng.randf_range(4.0, 8.0))


func _draw() -> void:
	# All outlines first, so that no letter covers the face of its neighbour.
	for index: int in LETTERS.length():
		_place(self, index)
		draw_string_outline(font, _get_origin(index) + Vector2(0.0, 14.0), LETTERS[index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, 44, Color(SHADE, 0.92))
	for index: int in LETTERS.length():
		_place(self, index)
		for step: int in range(DEPTH_STEPS, 0, -1):
			draw_string(font, _get_origin(index) + Vector2(0.0, step * 2.0), LETTERS[index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, DEPTH.darkened(step * 0.035))


func _draw_fill() -> void:
	for index: int in LETTERS.length():
		_place(_fill, index, _get_origin(index))
		_fill.draw_string(font, Vector2.ZERO, LETTERS[index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE)


func _draw_face() -> void:
	_place(_face, FACE_LETTER)
	var center := Vector2(0.0, FONT_SIZE * 0.27)
	var is_scared: bool = absf(_angles[FACE_LETTER]) > 0.05
	var is_blinking: bool = fmod(_time, 3.7) < 0.13 and not is_scared
	_face.draw_colored_polygon(OrganicShape.ellipse(center, Vector2(47.0, 59.0), 0.0, 32), SHADE)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = center + Vector2(side * 19.0, -6.0)
		if is_blinking:
			_face.draw_line(eye - Vector2(13.0, 0.0), eye + Vector2(13.0, 0.0), Color("ffc861"), 6.0, true)
			continue
		_face.draw_colored_polygon(OrganicShape.ellipse(eye, Vector2(15.0, 21.0 if is_scared else 18.0), 0.0, 22), Color.WHITE)
		_face.draw_circle(eye + _look * Vector2(6.0, 7.0), 5.0 if is_scared else 8.5, SHADE, true, -1.0, true)
	_draw_sparks()


## Little stars that twinkle around the letters.
func _draw_sparks() -> void:
	_face.draw_set_transform(Vector2.ZERO)
	var width: float = _get_total_width()
	for index: int in SPARKS:
		var cycle: float = _time * 0.42 + index * 0.37
		var glow: float = pow(maxf(sin(fposmod(cycle, 1.0) * PI), 0.0), 2.0)
		var place: float = fposmod(floorf(cycle) * 0.618 + index * 0.271, 1.0)
		var at := Vector2(size.x * 0.5 + (place - 0.5) * width * 1.12, size.y * (0.12 + 0.76 * fposmod(place * 7.3, 1.0)))
		var long: float = 26.0 * glow
		if long < 2.0:
			continue
		for turn: int in 2:
			var ray: Vector2 = Vector2.RIGHT.rotated(turn * PI * 0.5) * long
			var side: Vector2 = ray.orthogonal() * 0.13
			_face.draw_colored_polygon(PackedVector2Array([at + ray, at + side, at - ray, at - side]), Color(1.0, 0.98, 0.85, glow))


## Letters turn around their upper middle, like a loose sign, and rise and sink in a wave.
func _place(canvas: Control, index: int, shift := Vector2.ZERO) -> void:
	var x: float = (size.x - _get_total_width()) * 0.5
	for before: int in index:
		x += _width_of(LETTERS[before]) + SPACING
	var baseline: float = size.y * 0.5 + font.get_ascent(FONT_SIZE) * 0.36
	var wave: float = sin(_time * 1.9 - index * 0.62) * 7.0
	var turn: float = _angles[index] + sin(_time * 1.3 - index * 0.9) * 0.014
	var pivot := Vector2(x + _width_of(LETTERS[index]) * 0.5, baseline - FONT_SIZE * 0.62 + wave) + _offsets[index]
	canvas.draw_set_transform(pivot + shift.rotated(turn), turn)


func _get_origin(index: int) -> Vector2:
	return Vector2(-_width_of(LETTERS[index]) * 0.5, FONT_SIZE * 0.62)


func _get_total_width() -> float:
	var total: float = -SPACING
	for letter: String in LETTERS:
		total += _width_of(letter) + SPACING
	return total


func _width_of(letter: String) -> float:
	return font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x


func _move_letter(offset: Vector2, index: int) -> void:
	_offsets[index] = offset


func _turn_letter(angle: float, index: int) -> void:
	_angles[index] = angle


func _stop_tween() -> void:
	if _tween != null:
		_tween.kill()

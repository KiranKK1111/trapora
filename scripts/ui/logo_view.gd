class_name LogoView
extends Control
## The game's name in tall, widely spaced capitals with a line of light below. The letters arrive one after another.
## Now and then one of them comes loose, hangs and falls, just like the ground in the game.

signal letter_fell

const LETTERS: String = "TRAPORA"
const FONT_SIZE: int = 168
const SPACING: float = 38.0
const ARRIVE_TIME: float = 0.7
const ARRIVE_STAGGER: float = 0.09
const RISE: float = 26.0
const FALL_DISTANCE: float = 1100.0
const INK := Color(0.97, 0.94, 0.87)
const GOLD := Color(1.0, 0.8, 0.36)
const FILL: Shader = preload("res://shaders/logo_fill.gdshader")

@export var font: Font

var _offsets: Array[Vector2] = []
var _angles: Array[float] = []
var _shown: Array[float] = []
var _rng := RandomNumberGenerator.new()
var _timer := Timer.new()
var _tween: Tween
var _line: float = 0.0
var _fill := Control.new()


func _ready() -> void:
	_offsets.resize(LETTERS.length())
	_angles.resize(LETTERS.length())
	_shown.resize(LETTERS.length())
	add_child(_timer)
	_timer.one_shot = true
	_timer.timeout.connect(_trick)
	var paint := ShaderMaterial.new()
	paint.shader = FILL
	_fill.material = paint
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fill)
	_fill.draw.connect(_draw_fill)


## Lets the letters arrive and begins the occasional tricks.
func enter() -> void:
	_stop_tween()
	_tween = create_tween().set_parallel()
	_line = 0.0
	for index: int in LETTERS.length():
		_angles[index] = 0.0
		_offsets[index] = Vector2(0.0, RISE)
		_shown[index] = 0.0
		_tween.tween_method(_move_letter.bind(index), Vector2(0.0, RISE), Vector2.ZERO, ARRIVE_TIME) \
				.set_delay(index * ARRIVE_STAGGER).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_method(_show_letter.bind(index), 0.0, 1.0, ARRIVE_TIME).set_delay(index * ARRIVE_STAGGER)
	_tween.tween_method(_draw_line_to, 0.0, 1.0, 0.9).set_delay(0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_timer.start(4.5)


func leave() -> void:
	_timer.stop()


func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()
		_fill.queue_redraw()


func _trick() -> void:
	var index: int = _rng.randi_range(0, LETTERS.length() - 1)
	var side: float = 1.0 if _rng.randf() < 0.5 else -1.0
	_stop_tween()
	_tween = create_tween()
	# It comes loose on one side and hangs first, as a warning.
	_tween.tween_method(_turn_letter.bind(index), 0.0, side * 0.22, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(0.6)
	_tween.tween_callback(letter_fell.emit)
	_tween.tween_method(_move_letter.bind(index), Vector2.ZERO, Vector2(side * 40.0, FALL_DISTANCE), 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_interval(0.9)
	_tween.tween_callback(_turn_letter.bind(0.0, index))
	_tween.tween_callback(_show_letter.bind(0.0, index))
	_tween.tween_callback(_move_letter.bind(Vector2(0.0, RISE), index))
	_tween.tween_method(_show_letter.bind(index), 0.0, 1.0, ARRIVE_TIME)
	_tween.parallel().tween_method(_move_letter.bind(index), Vector2(0.0, RISE), Vector2.ZERO, ARRIVE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_timer.start(_rng.randf_range(6.0, 11.0))


func _draw() -> void:
	# A soft shadow lifts the letters off any scenery.
	for index: int in LETTERS.length():
		_place(self, index)
		draw_string(font, _get_origin(index) + Vector2(0.0, 5.0), LETTERS[index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color(0.0, 0.0, 0.03, 0.5 * _shown[index]))
	draw_set_transform(Vector2.ZERO)
	var width: float = _get_total_width() * 0.62 * _line
	var y: float = size.y * 0.5 + FONT_SIZE * 0.5
	if width > 1.0:
		draw_line(Vector2(size.x * 0.5 - width * 0.5, y), Vector2(size.x * 0.5 + width * 0.5, y), Color(GOLD, 0.85), 2.0, true)
		draw_circle(Vector2(size.x * 0.5, y), 4.0, GOLD, true, -1.0, true)


func _draw_fill() -> void:
	for index: int in LETTERS.length():
		_place(_fill, index, _get_origin(index))
		_fill.draw_string(font, Vector2.ZERO, LETTERS[index], HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color(INK, _shown[index]))


## Letters turn around their upper middle, like a sign that hangs by one nail.
func _place(canvas: Control, index: int, shift := Vector2.ZERO) -> void:
	var x: float = (size.x - _get_total_width()) * 0.5
	for before: int in index:
		x += _width_of(LETTERS[before]) + SPACING
	var baseline: float = size.y * 0.5 + font.get_ascent(FONT_SIZE) * 0.36
	var turn: float = _angles[index]
	var pivot := Vector2(x + _width_of(LETTERS[index]) * 0.5, baseline - FONT_SIZE * 0.62) + _offsets[index]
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


func _show_letter(share: float, index: int) -> void:
	_shown[index] = share


func _draw_line_to(share: float) -> void:
	_line = share


func _stop_tween() -> void:
	if _tween != null:
		_tween.kill()

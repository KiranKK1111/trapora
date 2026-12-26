class_name PrankScreen
extends CanvasLayer
## Jokes that happen to the picture and not to the level: it turns over, the light goes out, or a victory is announced
## that nobody has won. It lies above the level and below the display, so the buttons always stay where they are.

const PICTURE: Shader = preload("res://shaders/prank.gdshader")
const TURN_TIME: float = 0.32
const DARK_TIME: float = 0.18
const DARKNESS: float = 0.97
## The light of a mission in the dark, and of a trick that needs more of it.
const DUSK: float = 0.94
const RADIUS: float = 0.24
const DUSK_RADIUS: float = 0.42
const CARD_TIME: float = 1.05
const CARD_STAY: float = 1.0
const CARD_SIZE := Vector2(620.0, 190.0)
const EYES: int = 7
const OUTLINE := Color("2a1d3d")

@export var font: Font

var _picture := ColorRect.new()
var _material := ShaderMaterial.new()
var _eyes := Control.new()
var _card := Control.new()
## In some missions the light is out from the beginning to the end.
var is_night_mission: bool = false:
	set(value):
		is_night_mission = value
		stop()
var _turn: float = 1.0
var _wished_turn: float = 1.0
var _darkness: float = 0.0
var _wished_darkness: float = 0.0
var _radius: float = RADIUS
var _time: float = 0.0
## Seconds since the card appeared, or -1.
var _card_time: float = -1.0
var _spot := Vector2(0.5, 0.5)


func _ready() -> void:
	_material.shader = PICTURE
	_picture.material = _material
	for part: Control in [_picture, _eyes, _card]:
		part.set_anchors_preset(Control.PRESET_FULL_RECT)
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		part.hide()
		add_child(part)
	_eyes.draw.connect(_draw_eyes)
	_card.draw.connect(_draw_card)


func turn_over() -> void:
	_wished_turn = -1.0


func turn_off_light() -> void:
	_wished_darkness = DARKNESS
	_radius = RADIUS


## Leaves enough light to see the next step.
func dim_light() -> void:
	_wished_darkness = DUSK
	_radius = DUSK_RADIUS


func announce_victory() -> void:
	_card_time = 0.0


## Everything goes back to normal. With [param at_once] nothing is left on the screen a moment later.
func stop(at_once: bool = false) -> void:
	_wished_turn = 1.0
	_wished_darkness = 0.0
	if is_night_mission:
		dim_light()
	if at_once:
		_turn = 1.0
		_darkness = _wished_darkness
		_card_time = -1.0
		_process(0.0)


func is_turned() -> bool:
	return _wished_turn < 0.0


func is_dark() -> bool:
	return _wished_darkness > 0.0


## Whether anything is on the screen. Otherwise the layer costs nothing.
func is_busy() -> bool:
	return _picture.visible or _card.visible


## Moves the light to a place on the screen, in pixels.
func shine_on(at: Vector2) -> void:
	_spot = at / get_viewport().get_visible_rect().size


func _process(delta: float) -> void:
	_time += delta
	_turn = move_toward(_turn, _wished_turn, delta * 2.0 / TURN_TIME)
	_darkness = move_toward(_darkness, _wished_darkness, delta / DARK_TIME)
	_picture.visible = _turn != 1.0 or _darkness > 0.0
	_eyes.visible = _darkness > 0.5
	if _picture.visible:
		var size: Vector2 = get_viewport().get_visible_rect().size
		_material.set_shader_parameter(&"turn", _turn)
		_material.set_shader_parameter(&"darkness", _darkness)
		_material.set_shader_parameter(&"spot", _spot)
		_material.set_shader_parameter(&"radius", _radius)
		_material.set_shader_parameter(&"aspect", size.x / size.y)
	if _eyes.visible:
		_eyes.queue_redraw()
	if _card_time >= 0.0:
		_card_time += delta
		if _card_time > CARD_TIME + CARD_STAY + 0.3:
			_card_time = -1.0
		_card.queue_redraw()
	_card.visible = _card_time >= 0.0


## Somebody is watching in the dark. They blink, and they are never close to the player.
func _draw_eyes() -> void:
	var size: Vector2 = _eyes.size
	for index: int in EYES:
		var place := Vector2(fposmod(index * 0.379 + 0.08, 1.0), 0.22 + 0.5 * fposmod(index * 0.617, 1.0))
		if ((place - _spot) * Vector2(size.x / size.y, 1.0)).length() < _radius + 0.12:
			continue
		var blink: float = clampf(absf(sin(_time * (0.8 + index * 0.13) + index * 2.0)) * 5.0 - 0.3, 0.0, 1.0)
		var scale_by: float = 0.8 + 0.12 * (index % 4)
		for side: float in [-1.0, 1.0]:
			var eye: Vector2 = place * size + Vector2(side * 21.0 * scale_by, 0.0)
			_eyes.draw_set_transform(eye, 0.0, Vector2(1.0, maxf(blink, 0.06)) * scale_by)
			_eyes.draw_circle(Vector2.ZERO, 14.0, Color("fff3b0"), true, -1.0, true)
			_eyes.draw_circle((_spot * size - eye).normalized() * 5.0, 6.5, OUTLINE, true, -1.0, true)
	_eyes.draw_set_transform(Vector2.ZERO)


func _draw_card() -> void:
	var is_joke: bool = _card_time > CARD_TIME
	var age: float = _card_time - CARD_TIME if is_joke else _card_time
	var grown: float = minf(age / 0.16, 1.0)
	grown = 1.0 + 0.25 * sin(grown * PI) if is_joke else grown * (1.0 + 0.3 * sin(grown * PI))
	var leave: float = clampf((age - CARD_STAY) / 0.3, 0.0, 1.0) if is_joke else 0.0
	var tilt: float = -0.09 + 0.05 * sin(_time * 24.0) * maxf(1.0 - age * 2.0, 0.0) if is_joke else 0.0
	var middle := Vector2(_card.size.x * 0.5, 285.0 - 420.0 * leave * leave)
	_card.draw_set_transform(middle, tilt, Vector2.ONE * maxf(grown, 0.01))
	var half: Vector2 = CARD_SIZE * 0.5
	_card.draw_style_box(_create_box(OUTLINE), Rect2(-half - Vector2(7.0, 7.0), CARD_SIZE + Vector2(14.0, 14.0)))
	_card.draw_style_box(_create_box(Color("ff7a9a") if is_joke else Color("fff3d6")), Rect2(-half, CARD_SIZE))
	var text: String = "JUST KIDDING!" if is_joke else "LEVEL COMPLETE!"
	_card.draw_string(font, Vector2(-half.x, 58.0), text, HORIZONTAL_ALIGNMENT_CENTER, CARD_SIZE.x, 62, Color.WHITE if is_joke else Color("5a3a7a"))
	for index: int in 3:
		var at := Vector2((index - 1) * 96.0, -52.0 - (12.0 if index == 1 else 0.0))
		if is_joke:
			# The stars fall off, one after the other.
			var falling: float = maxf(age - index * 0.09, 0.0)
			at += Vector2((index - 1) * 160.0 * falling, 1500.0 * falling * falling - 420.0 * falling)
		_draw_star(at, 45.0, OUTLINE)
		_draw_star(at, 37.0, Color("ffce3a"))
	_card.draw_set_transform(Vector2.ZERO)


func _draw_star(at: Vector2, radius: float, color: Color) -> void:
	var outline := PackedVector2Array()
	for index: int in 10:
		outline.append(at + Vector2.from_angle(-PI * 0.5 + PI * index / 5.0) * radius * (1.0 if index % 2 == 0 else 0.52))
	_card.draw_colored_polygon(outline, color)


func _create_box(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(38)
	return box

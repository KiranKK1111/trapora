class_name TouchControls
extends Control
## Draws the on-screen controls and passes touches to a [TouchTracker].

const COLOR := Color("fff4de")
const BACKING := Color("0f0e22")
const PRESSED_BOOST: float = 1.6
const PRESSED_SCALE: float = 0.93
const KNOB_SCALE: float = 0.45
const ARROW_SCALE: float = 0.36

var _configuration: ControlConfiguration
var _tracker: TouchTracker


func setup(pad: VirtualPad, configuration: ControlConfiguration) -> void:
	_configuration = configuration
	_tracker = TouchTracker.new(pad, _create_layout())
	resized.connect(refresh_layout)
	queue_redraw()


## Call after the configuration changes.
func refresh_layout() -> void:
	release_all()
	_tracker.layout = _create_layout()


func release_all() -> void:
	_tracker.release_all()
	queue_redraw()


# Only presses that no button consumed reach the controls. Moves and releases are always followed, so a
# finger that slides over a button cannot get stuck.
func _unhandled_input(event: InputEvent) -> void:
	var touch := make_input_local(event) as InputEventScreenTouch
	if _can_play() and touch != null and touch.pressed and not touch.canceled:
		_tracker.press(touch.index, touch.position)
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not _can_play():
		return
	var touch := event as InputEventScreenTouch
	if touch != null and (not touch.pressed or touch.canceled):
		_tracker.release(touch.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		var drag := make_input_local(event) as InputEventScreenDrag
		_tracker.move(drag.index, drag.position)
		queue_redraw()


func _draw() -> void:
	if _tracker == null:
		return
	var layout: TouchLayout = _tracker.layout
	var axis: float = _tracker.get_axis()
	if layout.scheme == ControlConfiguration.Scheme.FLOATING_STICK:
		var origin: Vector2 = _tracker.get_stick_origin() if _tracker.is_steering() else layout.steer_center
		_draw_disc(origin, layout.radius, false)
		_draw_disc(origin + Vector2(axis * layout.radius, 0.0), layout.radius * KNOB_SCALE, _tracker.is_steering())
	else:
		_draw_button(layout.left_button, Vector2.LEFT, axis < 0.0)
		_draw_button(layout.right_button, Vector2.RIGHT, axis > 0.0)
	_draw_button(layout.jump_button, Vector2.UP, _tracker.is_jumping())


func _draw_button(center: Vector2, direction: Vector2, pressed: bool) -> void:
	var radius: float = _tracker.layout.radius * (PRESSED_SCALE if pressed else 1.0)
	_draw_disc(center, radius, pressed)
	var tip: Vector2 = direction * radius * ARROW_SCALE
	var side: Vector2 = tip.orthogonal() * 0.95
	var arrow := PackedVector2Array([center - tip * 0.45 + side, center + tip * 0.62, center - tip * 0.45 - side])
	var color := Color(COLOR, minf(_configuration.opacity * (PRESSED_BOOST if pressed else 1.25), 1.0))
	# One outline, because overlapping strokes would show through each other.
	var stroke: Array[PackedVector2Array] = Geometry2D.offset_polyline(arrow, radius * 0.07, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
	draw_colored_polygon(stroke[0], color)


func _draw_disc(center: Vector2, radius: float, pressed: bool) -> void:
	var strength: float = _configuration.opacity * (PRESSED_BOOST if pressed else 1.0)
	draw_circle(center, radius, Color(COLOR if pressed else BACKING, minf(strength * (0.25 if pressed else 0.7), 1.0)))
	draw_circle(center, radius, Color(COLOR, minf(strength * 0.5, 1.0)), false, 4.0, true)


func _can_play() -> bool:
	return _tracker != null and is_visible_in_tree() and not get_tree().paused


func _create_layout() -> TouchLayout:
	return TouchLayout.new(SafeArea.of(get_viewport()), _configuration)

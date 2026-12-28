class_name TouchControls
extends Control
## Draws the on-screen controls and passes touches to a [TouchTracker].

const COLOR := Color(0.95, 0.92, 0.86)
const GOLD := Color(1.0, 0.8, 0.36)
const BACKING := Color(0.02, 0.025, 0.05)
const PRESSED_BOOST: float = 1.6
const PRESSED_SCALE: float = 0.93
const KNOB_SCALE: float = 0.45
const ARROW_SCALE: float = 0.42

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
	# An open arrow of two thin strokes.
	var tip: Vector2 = direction * radius * ARROW_SCALE
	var side: Vector2 = tip.orthogonal() * 0.9
	var color := Color(GOLD if pressed else COLOR, minf(_configuration.opacity * (PRESSED_BOOST if pressed else 1.3), 1.0))
	var arrow := PackedVector2Array([center - tip * 0.3 + side, center + tip * 0.5, center - tip * 0.3 - side])
	draw_polyline(arrow, color, maxf(radius * 0.045, 2.5), true)


func _draw_disc(center: Vector2, radius: float, pressed: bool) -> void:
	var strength: float = _configuration.opacity * (PRESSED_BOOST if pressed else 1.0)
	draw_circle(center, radius, Color(COLOR if pressed else BACKING, minf(strength * (0.14 if pressed else 0.4), 1.0)), true, -1.0, true)
	draw_circle(center, radius, Color(GOLD if pressed else COLOR, minf(strength * (0.9 if pressed else 0.55), 1.0)), false, 2.0, true)


func _can_play() -> bool:
	return _tracker != null and is_visible_in_tree() and not get_tree().paused


func _create_layout() -> TouchLayout:
	return TouchLayout.new(SafeArea.of(get_viewport()), _configuration)

class_name ToggleSwitch
extends BaseButton
## A switch with a sliding knob.

const ON := Color(1.0, 0.8, 0.36)
const OFF := Color(0.95, 0.92, 0.86, 0.3)
const KNOB := Color(0.95, 0.92, 0.86)
const SLIDE_TIME: float = 0.12

var _share: float = 0.0


func _init() -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(124.0, 56.0)


func _process(delta: float) -> void:
	var target: float = float(button_pressed)
	if _share != target:
		_share = move_toward(_share, target, delta / SLIDE_TIME)
		queue_redraw()


func _draw() -> void:
	var y: float = size.y * 0.5
	var from := Vector2(size.x - 62.0, y)
	var to := Vector2(size.x - 18.0, y)
	var color: Color = OFF.lerp(ON, _share)
	# A short line, and a light that sits at one of its ends.
	draw_line(from, to, color, 2.0, true)
	var at: Vector2 = from.lerp(to, _share)
	draw_circle(at, 17.0, Color(ON, 0.16 * _share), true, -1.0, true)
	draw_circle(at, 10.0, KNOB.lerp(ON, _share), true, -1.0, true)

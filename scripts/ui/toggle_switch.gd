class_name ToggleSwitch
extends BaseButton
## A switch with a sliding knob.

const ON := Color("ffc861")
const OFF := Color(0.36, 0.34, 0.52)
const KNOB := Color("fff4de")
const SLIDE_TIME: float = 0.12

var _share: float = 0.0


func _init() -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = Vector2(124.0, 68.0)


func _process(delta: float) -> void:
	var target: float = float(button_pressed)
	if _share != target:
		_share = move_toward(_share, target, delta / SLIDE_TIME)
		queue_redraw()


func _draw() -> void:
	var half: float = 28.0
	var y: float = size.y * 0.5
	var from := Vector2(half + 4.0, y)
	var to := Vector2(size.x - half - 4.0, y)
	var color: Color = OFF.lerp(ON, _share)
	draw_circle(from, half, color, true, -1.0, true)
	draw_circle(to, half, color, true, -1.0, true)
	draw_rect(Rect2(from.x, y - half, to.x - from.x, half * 2.0), color)
	draw_circle(from.lerp(to, _share), half - 6.0, KNOB, true, -1.0, true)

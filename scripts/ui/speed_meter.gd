class_name SpeedMeter
extends CanvasLayer
## A line of numbers for whoever wants to know how smoothly the game runs on a device: pictures per second, the
## longest wait between two pictures in the last seconds, and what the screen could show.

const UPDATE_TIME: float = 0.5
## The longest frame is remembered for this long.
const MEMORY: float = 5.0

## The limit on pictures per second, or 0. Set by whoever sets it.
var limit: int = 0
var is_rich: bool = true

var _label := Label.new()
var _frames: int = 0
var _time: float = 0.0
var _longest: float = 0.0
var _longest_age: float = 0.0


func _init() -> void:
	layer = 90
	_label.anchor_left = 0.5
	_label.anchor_right = 0.5
	_label.offset_top = 6.0
	_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override(&"font_size", 22)
	_label.add_theme_color_override(&"font_color", Color(1.0, 1.0, 1.0, 0.85))
	_label.add_theme_color_override(&"font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	_label.add_theme_constant_override(&"outline_size", 6)
	add_child(_label)
	visible = false


func _process(delta: float) -> void:
	if not visible:
		return
	_frames += 1
	_time += delta
	_longest_age += delta
	if delta > _longest or _longest_age > MEMORY:
		_longest = delta
		_longest_age = 0.0
	if _time >= UPDATE_TIME:
		_label.text = describe(_frames / _time, _longest, DisplayServer.screen_get_refresh_rate(), limit, is_rich)
		_frames = 0
		_time = 0.0


## The line that is shown.
static func describe(pictures: float, longest: float, screen: float, held_at: int, rich: bool) -> String:
	var line: String = "%d pictures/s  ·  longest wait %d ms  ·  screen %d Hz" % [roundi(pictures), roundi(longest * 1000.0), roundi(screen)]
	if held_at > 0:
		line += "  ·  held at %d" % held_at
	return line + ("  ·  rich" if rich else "  ·  plain")

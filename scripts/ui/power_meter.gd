class_name PowerMeter
extends Control
## Shows the power level as a row of gems, or the time left while a star rush lasts.

const RADIUS: float = 17.0
const SPACING: float = 46.0
const SHADE := Color("241f45")
const EMPTY := Color(1.0, 1.0, 1.0, 0.16)
const NAMES: PackedStringArray = ["", "Brave Heart: survives a hit", "Fire Sparks: hits enemies ahead", "Sky Wings: jump again in the air",
	"Thunder Landing: land hard near enemies", "Golden Legend: enemies lose on touch", "Phoenix: rise again after a fall"]
const NAME_TIME: float = 2.8
const POP_TIME: float = 0.35

## One colour per level, starting with none.
var colors: Array[Color] = []
## How many levels there are. The last one has to be unlocked.
var limit: int = 5:
	set(value):
		limit = value
		custom_minimum_size.x = SPACING * limit + 20.0
		queue_redraw()

var _power: int = 0
var _pop: float = 1.0
var _name_time: float = 0.0
var _rush: float = 0.0
var _time: float = 0.0

@onready var _name_label: Label = get_node(^"../PowerName")


func _init() -> void:
	custom_minimum_size = Vector2(SPACING * 5.0 + 20.0, 56.0)


func show_power(power: int, is_gain: bool) -> void:
	_power = power
	_pop = 0.0
	_name_time = NAME_TIME if is_gain and power > 0 else 0.0
	_name_label.text = NAMES[power]
	queue_redraw()


## [param share] is the part of the star rush that is left, 0 when there is none.
func show_rush(share: float) -> void:
	if share != _rush:
		_rush = share
		queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_name_time = maxf(_name_time - delta, 0.0)
	_name_label.modulate.a = 0.0 if _rush > 0.0 else minf(_name_time * 2.5, 1.0)
	if _pop < 1.0:
		_pop = minf(_pop + delta / POP_TIME, 1.0)
		queue_redraw()


func _draw() -> void:
	var y: float = size.y * 0.5
	if _rush > 0.0:
		_draw_rush(y)
		return
	var last: float = 24.0 + SPACING * (limit - 1)
	draw_line(Vector2(24.0, y), Vector2(last, y), SHADE, 44.0)
	for x: float in [24.0, last]:
		draw_circle(Vector2(x, y), 22.0, SHADE, true, -1.0, true)
	for index: int in limit:
		var at := Vector2(24.0 + index * SPACING, y)
		if index >= _power:
			draw_circle(at, RADIUS * 0.6, EMPTY, true, -1.0, true)
			continue
		var grown: float = 1.0 + (0.6 * sin(_pop * PI) if index == _power - 1 else 0.0)
		_draw_heart(at, RADIUS * grown, colors[index + 1])


func _draw_heart(at: Vector2, radius: float, color: Color) -> void:
	var outline := PackedVector2Array()
	for index: int in 28:
		var angle: float = TAU * index / 28.0
		var x: float = pow(sin(angle), 3.0)
		var y: float = -(0.8125 * cos(angle) - 0.3125 * cos(2.0 * angle) - 0.125 * cos(3.0 * angle) - 0.0625 * cos(4.0 * angle))
		outline.append(at + Vector2(x, y) * radius)
	draw_colored_polygon(outline, color)
	draw_circle(at + Vector2(-0.4, -0.35) * radius, radius * 0.2, Color(1.0, 1.0, 1.0, 0.85), true, -1.0, true)


func _draw_rush(y: float) -> void:
	var length: float = SPACING * 9.0
	draw_line(Vector2(24.0, y), Vector2(24.0 + length, y), SHADE, 38.0)
	var parts: int = 24
	for index: int in parts:
		var from: float = float(index) / parts
		if from >= _rush:
			break
		var to: float = minf(float(index + 1) / parts, _rush)
		draw_line(Vector2(24.0 + length * from, y), Vector2(24.5 + length * to, y), Color.from_hsv(fposmod(from - _rush * 6.0, 1.0), 0.55, 1.0), 26.0)

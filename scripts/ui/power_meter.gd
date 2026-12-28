class_name PowerMeter
extends Control
## Shows the power level as a row of gems, or the time left while a star rush lasts.

const RADIUS: float = 6.0
const SPACING: float = 26.0
const LIGHT := Color(1.0, 0.86, 0.56)
const EMPTY := Color(0.95, 0.92, 0.86, 0.34)
const NAMES: PackedStringArray = ["", "Brave Heart: survives a hit", "Fire Sparks: hits enemies ahead", "Sky Wings: jump again in the air",
	"Thunder Landing: land hard near enemies", "Golden Legend: enemies lose on touch", "Phoenix: rise again after a fall"]
const NAME_TIME: float = 2.8
const POP_TIME: float = 0.35

## One colour per level, starting with none.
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
	custom_minimum_size = Vector2(SPACING * 5.0 + 20.0, 30.0)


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
	for index: int in limit:
		var at := Vector2(12.0 + index * SPACING, y)
		if index >= _power:
			draw_circle(at, RADIUS, EMPTY, false, 1.5, true)
			continue
		# Each hit the hero can take is one of the small lights that circle the wisp.
		var grown: float = 1.0 + (0.7 * sin(_pop * PI) if index == _power - 1 else 0.0)
		draw_circle(at, RADIUS * 2.1 * grown, Color(LIGHT, 0.16), true, -1.0, true)
		draw_circle(at, RADIUS * grown, LIGHT, true, -1.0, true)


## The time left of a star rush: a line of light that gets shorter.
func _draw_rush(y: float) -> void:
	var length: float = SPACING * 9.0
	draw_line(Vector2(6.0, y), Vector2(6.0 + length, y), EMPTY, 2.0, true)
	draw_line(Vector2(6.0, y), Vector2(6.0 + length * _rush, y), LIGHT, 3.0, true)
	draw_circle(Vector2(6.0 + length * _rush, y), 5.0, Color(1.0, 0.97, 0.86), true, -1.0, true)

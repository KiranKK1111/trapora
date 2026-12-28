class_name TideView
extends PieceView
## A sea of molten rock with a bright skin. It boils before it rises.

const LAVA: Shader = preload("res://shaders/lava.gdshader")
const DEPTH: float = 520.0
## How far the picture reaches above the level, for the waves.
const RIM: float = 24.0
## It also covers what the camera shows beside the level.
const MARGIN: float = 900.0
## The same in every world. In the colors of a cold one it would look like water, and people swim in water.
const HOT := Color(1.0, 0.5, 0.12)
## Only the part around the screen has sparks and light.
const REACH: float = 1300.0

var _paint := ShaderMaterial.new()
var _unrest: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2
	_paint.shader = LAVA
	var sea := ColorRect.new()
	sea.material = _paint
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sea.position = Vector2(-MARGIN, -RIM)
	sea.size = Vector2(model.rect.size.x + MARGIN * 2.0, DEPTH)
	add_child(sea)


func sync(delta: float) -> void:
	super(delta)
	_unrest = move_toward(_unrest, 1.0 if _is_boiling() else 0.0, delta * 2.0)
	_paint.set_shader_parameter(&"unrest", _unrest)


## Light on the air above, and glowing drops that fly in an arc.
func _draw() -> void:
	var middle: float = get_viewport().get_canvas_transform().affine_inverse().origin.x + get_viewport_rect().size.x * 0.4 - position.x
	_draw_soft(Vector2(middle, 0.0), Vector2(REACH * 1.5, 150.0 + 90.0 * _unrest), Color(HOT, 0.3 + 0.2 * _unrest))
	for index: int in 11 + int(23.0 * _unrest):
		var clock: float = _time * (0.75 + 0.11 * (index % 5)) + index * 0.37
		var life: float = fposmod(clock, 1.0)
		var way: float = (index * 7 % 9 - 4) * 9.0
		var high: float = (34.0 + index * 29 % 50) * (1.0 + 0.9 * _unrest)
		var at := Vector2(middle - REACH + fposmod(index * 211.0 + floorf(clock) * 137.0, REACH * 2.0) + way * life, 6.0 - high * 4.0 * life * (1.0 - life))
		var size: float = 4.0 + index % 4 * 1.7
		_draw_soft(at, Vector2.ONE * size * 4.0, Color(HOT, 0.5 * sin(life * PI)))
		_draw_soft(at, Vector2.ONE * size * 1.5, Color(HOT.lightened(0.55), sin(life * PI)))


func _is_boiling() -> bool:
	var share: float = (model as TideModel).get_share()
	return share >= TideModel.LOW and share < TideModel.HIGH

@abstract
class_name PictureView
extends PieceView
## Shows baked pictures, see tools/art/bake.gd. Creatures that lost sink and fade.

const CREATURE: Shader = preload("res://shaders/creature.gdshader")
const LOST_TIME: float = 0.7
const SINK: float = 90.0

var _lost_for: float = 0.0
var _picture: Texture2D
var _grid: Vector2i


func _init(p_model: PieceModel, theme: WorldTheme, sheet: StringName, paint: ShaderMaterial = null) -> void:
	super(p_model, theme)
	_picture = load(SpriteBatch.FOLDER % sheet)
	_grid = SpriteBatch.SHEETS[sheet]
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if paint != null:
		material = paint


## A material that bends the picture like a swimming body.
static func create_swim(sheet: StringName, wiggle: float, pace: float, waves: float = 4.5) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = CREATURE
	paint.set_shader_parameter(&"grid", Vector2(SpriteBatch.SHEETS[sheet]))
	paint.set_shader_parameter(&"wiggle", wiggle)
	paint.set_shader_parameter(&"pace", pace)
	paint.set_shader_parameter(&"waves", waves)
	return paint


func sync(delta: float) -> void:
	var foe: FoeModel = model as FoeModel
	_lost_for = _lost_for + delta if foe != null and foe.is_squashed else 0.0
	super(delta)


## Draws one cell of the sheet with its middle at [param center].
func _draw_cell(cell: int, center: Vector2, height: float, flip: Vector2 = Vector2.ONE, turn: float = 0.0, tint: Color = Color.WHITE, part := Rect2(0.0, 0.0, 1.0, 1.0)) -> void:
	var size: Vector2 = _picture.get_size() / Vector2(_grid)
	@warning_ignore("integer_division")
	var origin: Vector2 = Vector2(cell % _grid.x, cell / _grid.x) * size
	var shown := Vector2(height * size.x / size.y, height)
	var lost: float = clampf(_lost_for / LOST_TIME, 0.0, 1.0)
	draw_set_transform(center + Vector2(0.0, SINK * lost * lost), turn + lost * 2.4, flip)
	draw_texture_rect_region(_picture, Rect2((part.position - Vector2(0.5, 0.5)) * shown, part.size * shown), Rect2(origin + part.position * size, part.size * size), Color(tint, tint.a * (1.0 - lost)))
	draw_set_transform(Vector2.ZERO)

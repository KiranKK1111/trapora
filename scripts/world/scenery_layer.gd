@abstract
class_name SceneryLayer
extends Node2D
## One depth layer of a backdrop, drawn once from a seed. It repeats sideways without an end, so shapes near the
## right edge may reach past it: the next repetition continues there.

## Must match the repeat size of the parent [Parallax2D].
const WIDTH: float = 3840.0
## Below the floor, so the lower end is never seen through a gap.
const GROUND_Y: float = 1060.0
const HAZE_FULL_Y: float = 860.0
const BASE_Y: float = 880.0
## Tall screens show more above and below the level.
const ABOVE_SCREEN: float = -900.0
const SCENE: Shader = preload("res://shaders/scenery.gdshader")

@export var color: Color
## Colour near the ground, where mist gathers.
@export var haze: Color
@export var layer_seed: int = 1

## How far behind the level the layer lies: 0 just behind it, 1 at the sky. It follows from how slowly the layer moves.
var depth: float = 0.0

var _rng := RandomNumberGenerator.new()
var _batch: PolygonBatch


func _ready() -> void:
	var frame: Parallax2D = get_parent() as Parallax2D
	if frame != null:
		depth = clampf(1.0 - frame.scroll_scale.x, 0.0, 1.0)
	if material == null:
		var paint := ShaderMaterial.new()
		paint.shader = SCENE
		paint.set_shader_parameter(&"depth", depth)
		material = paint
	_rng.seed = layer_seed
	_place_pictures()


func _draw() -> void:
	_rng.seed = layer_seed
	_batch = PolygonBatch.new()
	_draw_scenery()
	_batch.draw_on(self)


## Adds the shapes of the layer to [member _batch], from back to front.
func _draw_scenery() -> void:
	pass


## Adds baked pictures with [method _add_pictures]. They stand behind the drawn shapes.
func _place_pictures() -> void:
	pass


## A sheet of pictures in the colours of this layer. Everything not in [param settings] gets a sensible default.
func _add_pictures(sheet: StringName, settings: Dictionary[StringName, Variant], haze_from: float) -> SpriteBatch:
	var paint: Dictionary[StringName, Variant] = {
		&"wood": color.lightened(0.18), &"leaf": color.lightened(0.18), &"accent": haze, &"haze": haze,
		&"haze_from": haze_from, &"haze_to": HAZE_FULL_Y + 60.0, &"shade": Color(color.darkened(0.45), 0.5), &"depth": depth,
	}
	paint.merge(settings, true)
	var batch := SpriteBatch.new(sheet)
	batch.material = SpriteBatch.create_paint(paint)
	batch.show_behind_parent = true
	batch.light_mask = light_mask
	add_child(batch)
	return batch


func _flip() -> bool:
	return _rng.randf() < 0.5


func _draw_gradient(outline: PackedVector2Array, haze_from: float) -> void:
	_batch.add_shape(outline, OrganicShape.vertical_gradient(outline, color, haze, haze_from, HAZE_FULL_Y))


func _draw_flat(outline: PackedVector2Array, fill: Color) -> void:
	var colors := PackedColorArray()
	colors.resize(outline.size())
	colors.fill(fill)
	_batch.add_shape(outline, colors)


## Closes the picture below the shapes. It fades in, so there is no edge to see through a pit.
func _draw_base(y: float = BASE_Y) -> void:
	_batch.add_shape(PackedVector2Array([Vector2(0.0, y - 90.0), Vector2(WIDTH, y - 90.0), Vector2(WIDTH, y), Vector2(0.0, y)]),
			PackedColorArray([Color(haze, 0.0), Color(haze, 0.0), haze, haze]))
	_draw_flat(PackedVector2Array([Vector2(0.0, y), Vector2(WIDTH, y), Vector2(WIDTH, GROUND_Y), Vector2(0.0, GROUND_Y)]), haze)

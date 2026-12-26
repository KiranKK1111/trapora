class_name WorldStage
extends Node2D
## Shows the scenery of the current world behind the level, and light and framing in front of it.

const SEED_STEP: int = 1009
const FRONT_Z: int = 3
const FRONT_SCROLL: float = 1.3
const SHAFTS: Shader = preload("res://shaders/light_shafts.gdshader")
const VIGNETTE: Shader = preload("res://shaders/vignette.gdshader")

## Light effects and the foreground. Without them the game is plainer but faster.
var is_rich: bool = true:
	set(value):
		is_rich = value
		if _front != null:
			_front.visible = value
		_glow.environment = _environment if value else null

var _backdrop: Node
var _front: Node2D
var _glow := WorldEnvironment.new()
var _environment := Environment.new()


func _init() -> void:
	_environment.background_mode = Environment.BG_CANVAS
	_environment.glow_enabled = true
	_environment.glow_normalized = false
	_environment.glow_intensity = 0.55
	_environment.glow_strength = 0.95
	_environment.glow_bloom = 0.04
	_environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	_environment.glow_hdr_threshold = 0.82
	_environment.adjustment_enabled = true
	_environment.adjustment_contrast = 1.05
	_environment.adjustment_saturation = 1.12
	_glow.environment = _environment


func _ready() -> void:
	add_child(_glow)


## [param variation] changes the arrangement of the scenery, so levels in the same world look different.
func show_world(theme: WorldTheme, variation: int) -> void:
	for old: Node in [_backdrop, _front]:
		if old != null:
			remove_child(old)
			old.queue_free()
	_backdrop = theme.backdrop.instantiate()
	for layer: SceneryLayer in _backdrop.find_children("*", "SceneryLayer", true, false):
		layer.layer_seed += variation * SEED_STEP
	add_child(_backdrop)
	_front = _create_front(theme, variation)
	_front.visible = is_rich
	add_child(_front)


func _create_front(theme: WorldTheme, variation: int) -> Node2D:
	var front := Node2D.new()
	front.name = "Front"
	front.z_index = FRONT_Z
	var frame := Parallax2D.new()
	frame.scroll_scale = Vector2(FRONT_SCROLL, 1.0)
	frame.repeat_size = Vector2(SceneryLayer.WIDTH, 0.0)
	frame.repeat_times = 3
	frame.add_child(ForegroundLayer.new(theme, variation))
	front.add_child(frame)
	if theme.light.a > 0.0:
		var shafts: ShaderMaterial = _add_screen(front, SHAFTS)
		shafts.set_shader_parameter(&"light_color", theme.light)
		shafts.set_shader_parameter(&"strength", theme.light.a * 0.3)
	_add_screen(front, VIGNETTE)
	return front


## Adds a rectangle that always covers the whole screen.
func _add_screen(front: Node2D, shader: Shader) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	var frame := Parallax2D.new()
	frame.scroll_scale = Vector2(0.0, 1.0)
	var area := ScreenRect.new()
	area.material = paint
	frame.add_child(area)
	front.add_child(frame)
	return paint

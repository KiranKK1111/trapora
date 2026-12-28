class_name WorldLight
extends RefCounted
## The light that all worlds share: a lantern the hero carries, and the dusk around it. The shaders read these values
## from `shaders/include/light.gdshaderinc`.

const PLAY: Shader = preload("res://shaders/play.gdshader")
const REACH: float = 540.0
const LANTERN := Color(1.1, 1.02, 0.9, 1.0)
## The colour of danger in every world. Nothing harmless may have it. It is bright enough to shine in the dusk.
const EMBER := Color(1.0, 0.33, 0.15)
const EMBER_CORE := Color(1.0, 0.6, 0.28)
## The colour of safety and reward.
const GOLD := Color(1.0, 0.8, 0.36)

## Where the middle of the hero is, in the level. Hunters look there.
static var hero_at := Vector2.INF

static var _paint: ShaderMaterial
static var _ground_paint: ShaderMaterial


## The paint for everything on the playing plane that has none of its own. One for all, so it is cheap.
static func get_paint() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = PLAY
	return _paint


## The paint for drawn ground. Its colours may be as bright as honey: they are still not lights.
static func get_ground_paint() -> ShaderMaterial:
	if _ground_paint == null:
		_ground_paint = ShaderMaterial.new()
		_ground_paint.shader = PLAY
		_ground_paint.set_shader_parameter(&"is_ground", true)
	return _ground_paint


static func move_lantern(at: Vector2) -> void:
	RenderingServer.global_shader_parameter_set(&"lantern_at", at)


## The light a great hunter brings. [param light] with alpha 0 puts it out.
static func set_beast(at: Vector2, light: Color, reach: float) -> void:
	RenderingServer.global_shader_parameter_set(&"beast_at", at)
	RenderingServer.global_shader_parameter_set(&"beast_light", light)
	RenderingServer.global_shader_parameter_set(&"beast_reach", reach)


## [param strength] 0 puts the lantern out, as on the title screen.
static func set_lantern(strength: float, reach: float = REACH) -> void:
	RenderingServer.global_shader_parameter_set(&"lantern_light", Color(LANTERN, strength))
	RenderingServer.global_shader_parameter_set(&"lantern_reach", reach)


## The two tones and the air of the scenery. [param tone] is how strongly it takes the tones, [param colour_left] how much
## of its own colours stays, [param air_share] how much air lies before the farthest layer.
static func set_grade(shadow: Color, light: Color, air: Color, tone: float, colour_left: float, air_share: float) -> void:
	RenderingServer.global_shader_parameter_set(&"grade_shadow", Color(shadow, tone))
	RenderingServer.global_shader_parameter_set(&"grade_light", Color(light, colour_left))
	RenderingServer.global_shader_parameter_set(&"grade_air", Color(air, air_share))


## [param tint] is what remains of colours out of reach of the lantern, [param colour_left] how much of their own
## colour. [param rim] shines on edges that face [param from].
static func set_dusk(tint: Color, colour_left: float, rim: Color, from: Vector2) -> void:
	RenderingServer.global_shader_parameter_set(&"dusk_tint", Color(tint, colour_left))
	RenderingServer.global_shader_parameter_set(&"rim_light", rim)
	RenderingServer.global_shader_parameter_set(&"rim_from", from.normalized())

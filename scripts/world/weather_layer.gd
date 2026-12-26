class_name WeatherLayer
extends ScreenRect
## Night or bad weather over the scenery of a world. It lies behind the level, so nothing important gets lost in the dark.

enum Kind { CLEAR, NIGHT, STORM }

const PAINT: Shader = preload("res://shaders/weather.gdshader")
const SHADES: Dictionary[Kind, Color] = {Kind.NIGHT: Color(0.035, 0.05, 0.22, 0.66), Kind.STORM: Color(0.13, 0.15, 0.24, 0.6)}
## What the ground looks like in this light.
const GROUND_TINTS: Dictionary[Kind, Color] = {Kind.CLEAR: Color.WHITE, Kind.NIGHT: Color(0.7, 0.76, 1.0), Kind.STORM: Color(0.82, 0.86, 0.94)}


func _init(kind: Kind) -> void:
	var paint := ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter(&"shade", SHADES[kind])
	paint.set_shader_parameter(&"star_light", 1.0 if kind == Kind.NIGHT else 0.0)
	paint.set_shader_parameter(&"rain", 1.0 if kind == Kind.STORM else 0.0)
	material = paint


## Plain graphics have less rain.
func set_rich(is_rich: bool) -> void:
	(material as ShaderMaterial).set_shader_parameter(&"is_rich", is_rich)

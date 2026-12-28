class_name ExitDoor
extends Node2D
## The destination: a glowing doorway between two trees that grew together. The origin is the middle of the doorstep.

const OPENING := Vector2(50.0, 92.0)
const LIGHT_TEXTURE: Texture2D = preload("res://resources/effects/soft_dot.tres")
const MOTES: PackedScene = preload("res://scenes/worlds/door_motes.tscn")
const PORTAL: Shader = preload("res://shaders/portal.gdshader")
const HALO_SIZE: float = 330.0
const PULSE_TIME: float = 1.6

var _theme: WorldTheme


func _init(cell: Vector2i, theme: WorldTheme) -> void:
	name = "ExitDoor"
	_theme = theme
	position = Playfield.floor_point(cell)
	add_child(_create_portal())
	add_child(_create_light())
	add_child(Sculpture.create(&"arches", 0, OPENING.x, get_bark(theme)))
	add_child(Sculpture.create(&"arches", 1, OPENING.x, theme.cover.lerp(theme.cover_highlight, 0.55)))
	add_child(MOTES.instantiate())


func _ready() -> void:
	var halo: Sprite2D = _create_halo()
	add_child(halo)
	var pulse: Tween = halo.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, ^"modulate:a", 0.24, PULSE_TIME)
	pulse.tween_property(halo, ^"modulate:a", 0.38, PULSE_TIME)


## Bark in the colours of a world, light enough to stand out from the ground.
static func get_bark(theme: WorldTheme) -> Color:
	return theme.door_frame.lerp(theme.door_frame_edge, 0.45).lightened(0.18)


func _create_portal() -> Polygon2D:
	var portal := Polygon2D.new()
	portal.polygon = _arch(OPENING)
	# Without a texture, Polygon2D passes these on unchanged, so they can run from 0 to 1.
	var mapping := PackedVector2Array()
	for point: Vector2 in portal.polygon:
		mapping.append(Vector2(point.x / OPENING.x + 0.5, point.y / OPENING.y + 1.0))
	portal.uv = mapping
	var light := ShaderMaterial.new()
	light.shader = PORTAL
	light.set_shader_parameter(&"core_color", _theme.door_core)
	light.set_shader_parameter(&"rim_color", _theme.door_rim)
	portal.material = light
	return portal


func _create_halo() -> Sprite2D:
	var halo := Sprite2D.new()
	halo.texture = LIGHT_TEXTURE
	halo.scale = Vector2.ONE * HALO_SIZE / LIGHT_TEXTURE.get_width()
	halo.position.y = -OPENING.y * 0.5
	halo.modulate = Color(_theme.door_rim, 0.38)
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	additive.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	halo.material = additive
	return halo


func _create_light() -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = LIGHT_TEXTURE
	light.texture_scale = 3.6
	light.color = _theme.door_rim
	light.energy = 0.6
	light.position.y = -OPENING.y * 0.5
	light.shadow_enabled = true
	light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	light.shadow_filter_smooth = 3.0
	light.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	return light


## The outline of a doorway standing on the origin, starting and ending at the floor.
func _arch(size: Vector2) -> PackedVector2Array:
	var half: float = size.x * 0.5
	var outline := PackedVector2Array([Vector2(-half, 0.0)])
	for index: int in 17:
		var direction := Vector2.from_angle(PI + PI * index / 16.0)
		outline.append(Vector2(direction.x * half, -size.y + half + direction.y * half))
	outline.append(Vector2(half, 0.0))
	return outline

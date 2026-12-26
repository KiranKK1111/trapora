class_name ExitDoor
extends Node2D
## The destination: a glowing doorway in a tree stump. The origin is the middle of the doorstep.

const OPENING := Vector2(50.0, 92.0)
const FRAME: float = 13.0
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
	add_child(MOTES.instantiate())


func _ready() -> void:
	var halo: Sprite2D = _create_halo()
	add_child(halo)
	var pulse: Tween = halo.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(halo, ^"modulate:a", 0.24, PULSE_TIME)
	pulse.tween_property(halo, ^"modulate:a", 0.38, PULSE_TIME)


func _draw() -> void:
	var outer: PackedVector2Array = _arch(OPENING + Vector2(FRAME * 2.0, FRAME))
	# Roots spread from the foot of the frame.
	for side: float in [-1.0, 1.0]:
		var foot := Vector2(side * (OPENING.x * 0.5 + FRAME * 0.5), -18.0)
		draw_colored_polygon(OrganicShape.tapered(foot, foot + Vector2(side * 4.0, 12.0), foot + Vector2(side * 24.0, 18.0), 15.0, 4.0, 6), _theme.door_frame)
	draw_colored_polygon(outer, _theme.door_frame)
	var edge: PackedVector2Array = _arch(OPENING + Vector2(5.0, 2.5))
	draw_polyline(edge, _theme.door_frame_edge, 5.0, true)
	# Two leaves on top make the outline easy to recognise.
	for side: float in [-1.0, 1.0]:
		var stem := Vector2(0.0, -OPENING.y - FRAME + 2.0)
		draw_colored_polygon(OrganicShape.ellipse(stem + Vector2(side * 13.0, -7.0), Vector2(14.0, 6.0), side * -0.45, 16),
				_theme.cover_highlight if side > 0.0 else _theme.cover)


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

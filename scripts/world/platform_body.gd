class_name PlatformBody
extends Node2D
## The earth, bricks or planks of a block, from a baked picture that repeats. It gets darker with the depth.

const DEPTH_FADE: float = 420.0
const SHEETS: Dictionary[WorldTheme.Ground, StringName] = {
	WorldTheme.Ground.EARTH: &"earth", WorldTheme.Ground.BRICKS: &"bricks", WorldTheme.Ground.PLANKS: &"planks",
}

var _outline: PackedVector2Array
var _theme: WorldTheme
var _texture: Texture2D
var _shift: Vector2


func _init(outline: PackedVector2Array, theme: WorldTheme, body_seed: int) -> void:
	_outline = outline
	_theme = theme
	show_behind_parent = true
	if not SHEETS.has(theme.ground):
		material = WorldLight.get_ground_paint()
		return
	_texture = load(SpriteBatch.FOLDER % SHEETS[theme.ground])
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	material = PlatformSkin.get_paint(theme, &"body", _mix_colors)
	if theme.ground == WorldTheme.Ground.EARTH:
		_shift = Vector2(body_seed % 977, body_seed % 613)


static func _mix_colors(theme: WorldTheme) -> ShaderMaterial:
	return SpriteBatch.create_paint({
		&"wood": theme.body_top.lightened(0.12), &"leaf": theme.stone.lightened(0.06), &"accent": theme.accent, &"haze": theme.body_bottom,
		&"haze_from": -60.0, &"haze_to": DEPTH_FADE, &"shade": Color(theme.body_bottom, 0.6), &"light": 1.22,
	})


func _draw() -> void:
	if _texture == null:
		draw_polygon(_outline, OrganicShape.vertical_gradient(_outline, _theme.body_top, _theme.body_bottom, 0.0, 260.0))
		return
	var uvs := PackedVector2Array()
	for point: Vector2 in _outline:
		uvs.append((point + _shift) / _texture.get_size())
	draw_polygon(_outline, PackedColorArray([Color(0.0, 1.0, 0.0, 1.0)]), uvs, _texture)

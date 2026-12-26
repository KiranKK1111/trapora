class_name SoftGlow
extends RefCounted
## Creates light spots that add to the picture. Much cheaper than real lights.

const DOT: Texture2D = preload("res://resources/effects/soft_dot.tres")
static var _additive: CanvasItemMaterial


static func create(center: Vector2, size: float, color: Color, strength: float) -> Sprite2D:
	if _additive == null:
		_additive = CanvasItemMaterial.new()
		_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_additive.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var glow := Sprite2D.new()
	glow.texture = DOT
	glow.material = _additive
	glow.position = center
	glow.scale = Vector2.ONE * size / DOT.get_width()
	glow.modulate = Color(color, strength)
	glow.show_behind_parent = true
	return glow

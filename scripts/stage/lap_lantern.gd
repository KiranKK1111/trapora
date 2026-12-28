class_name LapLantern
extends Node2D
## Marks the start of a lap. After it is lit, the player comes back here instead of to the start of the level.

const UNIT: float = 40.0
const LAMP := Vector2(26.0, -84.0)
const LIGHT_TIME: float = 0.45

var _theme: WorldTheme
var _is_lit: bool = false
var _glow: Sprite2D
var _brightness: float = 0.0


func _init(cell: Vector2i, theme: WorldTheme) -> void:
	name = "LapLantern"
	_theme = theme
	position = Playfield.floor_point(cell) - Vector2(38.0, 0.0)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_glow = SoftGlow.create(LAMP, 340.0, theme.door_rim, 1.0)
	_glow.modulate.a = 0.0
	add_child(_glow)


func set_lit(lit: bool) -> void:
	if lit == _is_lit:
		return
	_is_lit = lit
	if is_inside_tree() and lit:
		var tween: Tween = create_tween()
		tween.tween_method(_set_brightness, 1.8, 1.0, LIGHT_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_set_brightness(1.0 if lit else 0.0)


func _set_brightness(brightness: float) -> void:
	_brightness = brightness
	_glow.modulate.a = 0.5 * brightness
	queue_redraw()


func _draw() -> void:
	Sculpture.draw_shadow(self, Vector2(2.0, 0.0), 20.0)
	Sculpture.draw(self, &"lantern", 0, Transform2D.IDENTITY, UNIT)
	if _brightness > 0.0:
		Sculpture.draw(self, &"lantern", 1, Transform2D.IDENTITY, UNIT, Color(1.0, 1.0, 1.0, minf(_brightness, 1.0)))

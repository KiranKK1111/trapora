class_name LapLantern
extends Node2D
## Marks the start of a lap. After it is lit, the player comes back here instead of to the start of the level.

const HEIGHT: float = 118.0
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
	var wood: Color = _theme.door_frame.lerp(_theme.door_frame_edge, 0.45)
	var edge: Color = _theme.door_frame_edge.lightened(0.2)
	draw_colored_polygon(OrganicShape.tapered(Vector2(0.0, 2.0), Vector2(-5.0, -60.0), Vector2(0.0, -HEIGHT), 15.0, 8.0), wood)
	draw_colored_polygon(OrganicShape.tapered(Vector2(-1.0, -HEIGHT + 4.0), Vector2(14.0, -HEIGHT - 12.0), Vector2(27.0, -HEIGHT + 8.0), 8.0, 4.0), wood)
	draw_line(Vector2(-4.5, -4.0), Vector2(-5.0, -HEIGHT + 14.0), Color(edge, 0.7), 2.0, true)
	draw_line(Vector2(26.0, -HEIGHT + 8.0), LAMP + Vector2(0.0, -17.0), edge, 2.5, true)
	var lit: float = clampf(_brightness, 0.0, 1.0)
	var glass: PackedVector2Array = OrganicShape.ellipse(LAMP, Vector2(15.0, 18.0), 0.0, 26)
	draw_colored_polygon(glass, _theme.body_bottom.lerp(_theme.door_rim, lit))
	draw_colored_polygon(OrganicShape.ellipse(LAMP + Vector2(0.0, 3.0), Vector2(9.0, 11.0), 0.0, 20), _theme.stone.lerp(_theme.door_core, lit))
	glass.append(glass[0])
	draw_polyline(glass, edge, 2.6, true)
	for y: float in [-18.0, 17.0]:
		draw_colored_polygon(OrganicShape.ellipse(LAMP + Vector2(0.0, y), Vector2(11.0, 4.0), 0.0, 16), edge)

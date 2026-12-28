@abstract
class_name PieceView
extends Node2D
## Shows one piece of a level. The origin is the top left corner of the piece's area.

var model: PieceModel

## While somebody is being caught, a [CatchScene] moves the piece: where it lunges, how it leans and swells, how wide its
## mouth is open (or below 0 when it decides itself), and how far it has drawn back.
var lunge := Vector2.ZERO
var tilt: float = 0.0
var growth: float = 1.0
var opening: float = -1.0
var pull: float = 0.0
## Whether it has turned round to look at whom it caught.
var is_turned: bool = false

var _theme: WorldTheme
var _own_layer: int = 0
var _is_lifted: bool = false
var _time: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	model = p_model
	_theme = theme
	position = model.rect.position
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material = WorldLight.get_paint()
	# Different pieces of the same kind should not move in step.
	_time = fposmod(position.x * 0.0137, 10.0)


## Call after every simulation step while the piece is on screen.
func sync(delta: float) -> void:
	_time += delta
	if _is_seizing():
		var half: Vector2 = model.rect.size * 0.5
		transform = Transform2D(tilt, Vector2(-growth if is_turned else growth, growth), 0.0, model.rect.position + lunge + half) * Transform2D(0.0, -half)
	else:
		position = model.rect.position
	queue_redraw()


## Shows the piece in front of whom it caught.
func raise_to(layer: int) -> void:
	if not _is_lifted:
		_own_layer = z_index
	_is_lifted = true
	z_index = layer


## Everything is over, and the piece is itself again.
func release() -> void:
	if _is_lifted:
		z_index = _own_layer
	_is_lifted = false
	lunge = Vector2.ZERO
	tilt = 0.0
	growth = 1.0
	opening = -1.0
	pull = 0.0
	is_turned = false
	modulate.a = 1.0
	rotation = 0.0
	scale = Vector2.ONE


func _is_seizing() -> bool:
	return lunge != Vector2.ZERO or tilt != 0.0 or growth != 1.0 or is_turned


## A soft light behind something that glows.
func _create_glow(center: Vector2, size: float, color: Color, strength: float) -> Sprite2D:
	return SoftGlow.create(center, size, color, strength)


## Real things keep their own colours, with a touch of the light of their world.
func _get_light(strength: float = 0.16) -> Color:
	return Color.WHITE.lerp(_theme.cover_highlight.lerp(Color.WHITE, 0.35), strength)


## The colour of grey stone pictures.
func _get_stone(lighter: float = 0.35) -> Color:
	return _theme.stone.lightened(lighter)


## A spot of light, smoke or mist without an edge. [param half] is half its size.
func _draw_soft(at: Vector2, half: Vector2, tint: Color) -> void:
	draw_texture_rect(Sculpture.SOFT, Rect2(at - half, half * 2.0), false, tint)


## A cloud of many soft balls: light from above, shade below. Every puff is x, y and radius.
func _draw_puffs(middle: Vector2, size: Vector2, dark: Color, light: Color, drift: float) -> void:
	for layer: int in 2:
		for index: int in 22:
			var angle: float = index * 2.4
			var far: float = sqrt((index + 0.5) / 22.0)
			var at := Vector2(cos(angle) * far, sin(angle) * far * (0.62 if sin(angle) > 0.0 else 1.0))
			var radius: float = lerpf(0.62, 0.36, far) * (1.0 + 0.18 * sin(index * 3.7))
			var wander := Vector2(sin(_time * drift + index), cos(_time * drift * 0.8 + index * 1.7)) * 0.03
			var bright: float = clampf(0.5 - at.y * 0.55 + 0.12 * sin(index * 5.1), 0.0, 1.0)
			var lift := Vector2(0.03, -0.13) if layer == 1 else Vector2.ZERO
			_draw_soft(middle + (at * 0.72 + wander + lift) * size, Vector2.ONE * radius * minf(size.x, size.y) * (1.55 if layer == 0 else 0.95),
					Color(dark.lerp(light, bright * (0.55 if layer == 0 else 1.0)), dark.a * (0.85 if layer == 0 else 0.6 * bright)))

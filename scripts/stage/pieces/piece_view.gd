@abstract
class_name PieceView
extends Node2D
## Shows one piece of a level. The origin is the top left corner of the piece's area.

var model: PieceModel

var _theme: WorldTheme
var _time: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	model = p_model
	_theme = theme
	position = model.rect.position
	# Different pieces of the same kind should not move in step.
	_time = fposmod(position.x * 0.0137, 10.0)


## Call after every simulation step while the piece is on screen.
func sync(delta: float) -> void:
	_time += delta
	position = model.rect.position
	queue_redraw()


## A soft light behind something that glows.
func _create_glow(center: Vector2, size: float, color: Color, strength: float) -> Sprite2D:
	return SoftGlow.create(center, size, color, strength)

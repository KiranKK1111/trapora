class_name TimberView
extends PictureView
## A tree that falls, and is a bridge afterwards.

## The trunk in the picture is 3.6 of 4.0 high.
const SCALE: float = 4.0 / 3.6


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"timber", PlatformSkin.get_paint(theme, &"plants", DecorPainter.create_paint))


func _draw() -> void:
	var tree: TimberModel = model
	var length: float = tree.spec.cells.size.y * Playfield.CELL
	var height: float = length * SCALE
	var shake: float = 0.0
	if tree.state == TimberModel.State.CREAKING:
		shake = 0.05 * sin(_time * 38.0) * minf(tree.time * 3.0, 1.0)
	var foot: Vector2 = tree.get_foot() - tree.rect.position - Vector2(0.0, tree.get_tilt() * 2.0)
	var turn: float = tree.get_way() * tree.get_tilt() * PI * 0.5 + shake
	# The shader reads the colour as wind, light, haze and opacity.
	_draw_cell(0, foot + Vector2(0.0, -height * 0.5).rotated(turn), height, Vector2.ONE, turn, Color(0.0, 1.0, 0.0, 1.0))

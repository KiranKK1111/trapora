class_name PufferView
extends PictureView
## A puffer fish, small or full of water and spines.

const SMALL_PICTURE: int = 1
const LARGE_PICTURE: int = 2
## Height of the pictures compared with the body in them.
const SMALL_SCALE: float = 3.2
const LARGE_SCALE: float = 1.24


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.03, 9.0))


func _draw() -> void:
	var puffer: PufferModel = model
	var size: float = puffer.rect.size.x
	var is_large: bool = puffer.swell > 0.25
	var tremble: float = 0.04 * sin(_time * 50.0) if puffer.is_scared and puffer.swell < 1.0 else 0.0
	_draw_cell(LARGE_PICTURE if is_large else SMALL_PICTURE, Vector2.ONE * size * 0.5, size * (LARGE_SCALE if is_large else SMALL_SCALE),
			Vector2(puffer.facing * (1.0 + tremble), 1.0 - tremble), 0.05 * sin(_time * 2.0))

class_name JellyView
extends PictureView
## A jellyfish. Its bell opens and closes with every pulse.

const PICTURE: int = 5
const HEIGHT: float = 122.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.0, 1.0))
	add_child(_create_glow(model.rect.size * 0.5, 190.0, Color("ff9ae8"), 0.3))


func _draw() -> void:
	var beat: float = sin((model as JellyModel).get_share() * TAU * JellyModel.PULSES)
	_draw_cell(PICTURE, model.rect.size * 0.5 + Vector2(0.0, 6.0), HEIGHT, Vector2(1.0 - beat * 0.1, 1.0 + beat * 0.12), 0.06 * sin(_time * 1.3), Color(1.0, 1.0, 1.0, 0.9))

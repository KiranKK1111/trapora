class_name HunterView
extends PictureView
## A shark, or a pike in a lake. While it takes aim, only its eyes show from afar.

const SHARK: int = 0
const PIKE: int = 6
const HEIGHT: float = 132.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.07, 8.0, 3.4))


func _draw() -> void:
	var hunter: HunterModel = model
	var center: Vector2 = hunter.rect.size * 0.5
	if hunter.state == HunterModel.State.LURKING:
		return
	var is_far: bool = hunter.state == HunterModel.State.AIMING
	var tint: Color = Color(theme_shadow(), 0.75) if is_far else Color.WHITE
	_draw_cell(SHARK if _theme.is_salty else PIKE, center, HEIGHT, Vector2(hunter.way, 1.0), 0.035 * sin(_time * 3.0), tint)


func theme_shadow() -> Color:
	return _theme.water_deep.lightened(0.15)

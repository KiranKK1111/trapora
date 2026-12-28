class_name HunterView
extends PictureView
## A shark, or a pike in a lake. While it takes aim, only its eyes show from afar.

const SHARK: int = 0
const PIKE: int = 6
## The same with open jaws.
const SHARK_BITING: int = 7
const PIKE_BITING: int = 8
const HEIGHT: float = 132.0
## From the middle of the body, for one that swims to the right.
const MOUTH := Vector2(96.0, 12.0)


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.07, 8.0, 3.4))


func get_mouth() -> Vector2:
	var way: float = (model as HunterModel).way
	return model.rect.position + lunge + model.rect.size * 0.5 + (MOUTH * Vector2(way, 1.0)).rotated(tilt)


func _draw() -> void:
	var hunter: HunterModel = model
	var center: Vector2 = hunter.rect.size * 0.5
	if hunter.state == HunterModel.State.LURKING:
		return
	var is_far: bool = hunter.state == HunterModel.State.AIMING
	var tint: Color = Color(theme_shadow(), 0.75) if is_far else Color.WHITE
	var is_biting: bool = opening > 0.3 or (opening < -0.5 and hunter.state == HunterModel.State.DASHING)
	var picture: int = (SHARK_BITING if is_biting else SHARK) if _theme.is_salty else (PIKE_BITING if is_biting else PIKE)
	_draw_cell(picture, center, HEIGHT, Vector2(hunter.way, 1.0), 0.035 * sin(_time * 3.0), tint)


func theme_shadow() -> Color:
	return _theme.water_deep.lightened(0.15)

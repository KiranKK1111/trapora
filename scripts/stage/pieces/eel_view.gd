class_name EelView
extends PictureView
## An eel that shoots out of a hole in the rock.

const PICTURE: int = 3
## The same with open jaws.
const BITING: int = 9
const HEIGHT: float = 172.0
## Where the tip of the nose is in the picture.
const NOSE: float = 0.965


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.02, 5.0))


func get_den() -> Vector2:
	var eel: EelModel = model
	return eel.rect.position + Vector2(eel.rect.size.x * 0.5, eel.rect.size.y if eel.spec.travel.y < 0.0 else 0.0)


func get_nose() -> Vector2:
	var eel: EelModel = model
	return get_den() + Vector2(0.0, signf(eel.spec.travel.y) * eel.length * (1.0 - pull))


func _draw() -> void:
	var eel: EelModel = model
	var out: float = eel.length * (1.0 - pull)
	var up: float = signf(eel.spec.travel.y)
	var den := Vector2(eel.rect.size.x * 0.5, eel.rect.size.y if up < 0.0 else 0.0)
	var hole: Color = _theme.water_deep.darkened(0.75)
	draw_colored_polygon(OrganicShape.ellipse(den, Vector2(48.0, 17.0), 0.0, 24), _theme.water_deep.lerp(Color("8a7a66"), 0.4))
	draw_colored_polygon(OrganicShape.ellipse(den, Vector2(38.0, 11.0), 0.0, 24), hole)
	if out < 2.0:
		return
	# Only what is out of the den is drawn, from the nose back.
	var shown: float = minf(out / (HEIGHT * 2.0), NOSE - 0.02)
	var center: Vector2 = den + Vector2(0.0, up * (out - (NOSE - 0.5) * HEIGHT * 2.0))
	var is_biting: bool = opening > 0.4 if opening >= 0.0 else eel.length > HEIGHT * 0.6
	_draw_cell(BITING if is_biting else PICTURE, center, HEIGHT, Vector2(1.0, -up), up * PI * 0.5, Color.WHITE, Rect2(NOSE - shown, 0.0, shown + 1.0 - NOSE, 1.0))

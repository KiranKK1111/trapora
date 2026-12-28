class_name ClamView
extends PictureView
## A giant clam. Its two shells are the two halves of one picture.

const PICTURE: int = 4
## The shells are a little smaller than their half of the picture.
const FILL: float = 1.12
const OPEN_LIFT: float = 0.3
const OPEN_TURN: float = -0.42


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme, &"beasts", create_swim(&"beasts", 0.0, 1.0))
	add_child(_create_glow(Vector2(model.rect.size.x * 0.5, 18.0), 130.0, Color("fff6e0"), 0.35))


func _draw() -> void:
	var clam: ClamModel = model
	var wide: float = clam.rect.size.x * FILL
	var gape: float = 1.0
	match clam.state:
		ClamModel.State.SNAPPING:
			gape = 1.0 + 0.12 * sin(_time * 60.0) if clam.time < ClamModel.SNAP_TIME * 0.6 else 1.0 - (clam.time / ClamModel.SNAP_TIME - 0.6) / 0.4
		ClamModel.State.SHUT:
			gape = maxf(clam.time / ClamModel.SHUT_TIME - 0.85, 0.0) / 0.15
	if opening >= 0.0:
		gape = opening
	(get_child(0) as Node2D).visible = clam.has_pearl and gape > 0.3
	var middle := Vector2(clam.rect.size.x * 0.5, clam.rect.size.y - wide * 0.2)
	_draw_cell(PICTURE, middle + Vector2(wide * 0.5, 0.0), wide, Vector2.ONE, 0.0, Color.WHITE, Rect2(0.0, 0.0, 0.5, 1.0))
	if not clam.has_pearl:
		draw_colored_polygon(OrganicShape.ellipse(middle + Vector2(0.0, -wide * 0.15), Vector2(wide * 0.12, wide * 0.09)), Color("8a3fc0"))
	# The hinge is at the back on the left.
	var turn: float = OPEN_TURN * gape
	var hinge: Vector2 = middle + Vector2(-wide * 0.42, -wide * 0.02)
	var half := Vector2(wide * 0.42, -wide * 0.13 - wide * OPEN_LIFT * 0.3 * gape)
	_draw_cell(PICTURE, hinge + half.rotated(turn) - Vector2(wide * 0.5, 0.0).rotated(turn), wide, Vector2.ONE, turn, Color.WHITE, Rect2(0.5, 0.0, 0.5, 1.0))

class_name DropperView
extends PieceView
## A spiky pod hanging on a vine from somewhere above.

const VINE_LENGTH: float = 900.0

var _home: Vector2


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_home = model.rect.position


func _draw() -> void:
	var dropper: DropperModel = model
	var radius: float = DropperModel.RADIUS
	var center := Vector2(radius, radius)
	var sway: float = sin(_time * 1.6) * 3.0
	if dropper.state == DropperModel.State.TREMBLING:
		sway = sin(dropper.time * 62.0) * 4.5
	# The vine stays where it was when the pod lets go.
	var anchor: Vector2 = _home - position + Vector2(radius, 0.0)
	var vine := PackedVector2Array()
	for step: int in 16:
		vine.append(anchor + Vector2(4.0 * sin(step * 1.7) * minf(step, 3.0) / 3.0, -VINE_LENGTH * step / 15.0))
	draw_polyline(vine, _theme.roots.darkened(0.35), 6.5, true)
	draw_polyline(Transform2D(0.0, Vector2(1.2, 0.0)) * vine, _theme.roots.lightened(0.12), 2.6, true)
	if dropper.state == DropperModel.State.BURST:
		return
	if dropper.state != DropperModel.State.FALLING:
		center.x += sway
	Sculpture.draw(self, &"burr", 0, Transform2D(sway * 0.02, center), (radius + 9.0) / 0.93, _get_light())

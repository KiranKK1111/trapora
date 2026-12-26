class_name DropperView
extends PieceView
## A spiky pod hanging on a vine from somewhere above.

const VINE_LENGTH: float = 900.0
const SPIKES: int = 9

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
	draw_line(anchor + Vector2(0.0, -VINE_LENGTH), anchor, _theme.roots.lightened(0.12), 5.0, true)
	draw_colored_polygon(OrganicShape.ellipse(anchor + Vector2(11.0, -34.0), Vector2(13.0, 5.0), 0.5, 14), _theme.cover)
	draw_colored_polygon(OrganicShape.ellipse(anchor + Vector2(-11.0, -62.0), Vector2(13.0, 5.0), -0.5, 14), _theme.cover)
	if dropper.state == DropperModel.State.BURST:
		return
	if dropper.state != DropperModel.State.FALLING:
		center.x += sway
	for index: int in SPIKES:
		var direction := Vector2.from_angle(TAU * index / SPIKES + 0.35)
		var foot: Vector2 = center + direction * radius * 0.62
		draw_colored_polygon(OrganicShape.tapered(foot, foot + direction * 6.0, center + direction * (radius + 9.0), 13.0, 1.0, 4), _theme.thorn_tip)
	var pod: PackedVector2Array = OrganicShape.ellipse(center, Vector2(radius - 3.0, radius - 1.0), 0.0, 26)
	draw_polygon(pod, OrganicShape.vertical_gradient(pod, _theme.thorn_tip.lerp(_theme.thorn_base, 0.35), _theme.thorn_base, 4.0, radius * 1.9))
	draw_colored_polygon(OrganicShape.ellipse(center + Vector2(-7.0, -9.0), Vector2(6.0, 3.4), -0.5, 12), Color(1.0, 1.0, 1.0, 0.4))
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(OrganicShape.ellipse(center + Vector2(side * 9.0, -radius + 2.0), Vector2(11.0, 4.5), side * 0.35, 12), _theme.cover_highlight)

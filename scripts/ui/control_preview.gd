class_name ControlPreview
extends Control
## A small phone that shows where the touch controls will be.

const SCALE: float = 0.2

var _configuration: ControlConfiguration


func show_configuration(configuration: ControlConfiguration) -> void:
	_configuration = configuration
	queue_redraw()


func _draw() -> void:
	if _configuration == null:
		return
	var screen: Vector2 = size / SCALE
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.055, 0.08))
	draw_rect(Rect2(0.0, size.y * 0.76, size.x, size.y * 0.24), Color(0.02, 0.025, 0.04))
	draw_rect(Rect2(0.0, size.y * 0.76, size.x, 2.0), Color(0.95, 0.92, 0.86, 0.3))
	var layout := TouchLayout.new(Rect2(Vector2.ZERO, screen), _configuration)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * SCALE)
	if _configuration.scheme == ControlConfiguration.Scheme.FLOATING_STICK:
		_draw_disc(layout.steer_center, layout.radius)
		_draw_disc(layout.steer_center + Vector2(layout.radius * 0.6, 0.0), layout.radius * 0.45)
	else:
		_draw_disc(layout.left_button, layout.radius)
		_draw_disc(layout.right_button, layout.radius)
	_draw_disc(layout.jump_button, layout.radius)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.95, 0.92, 0.86, 0.2), false, 1.0)


func _draw_disc(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, Color(TouchControls.COLOR, _configuration.opacity * 0.2), true, -1.0, true)
	draw_circle(center, radius, Color(TouchControls.COLOR, _configuration.opacity), false, 3.0, true)

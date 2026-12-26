class_name ScreenRect
extends ColorRect
## A rectangle that covers the visible part of the world on every screen shape. Its parent must not scroll sideways.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(_cover)
	_cover()


func _cover() -> void:
	# Large enough for every zoom, and always centred on the screen.
	var visible_size: Vector2 = get_viewport_rect().size
	size = visible_size + Vector2(4.0, 4.0)
	position = Vector2(-2.0, (Playfield.SCREEN.y - visible_size.y) * 0.5 - 2.0)

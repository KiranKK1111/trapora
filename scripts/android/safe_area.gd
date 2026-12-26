class_name SafeArea
extends RefCounted
## Converts the display's cutout-free area into viewport coordinates.


static func of(viewport: Viewport) -> Rect2:
	var visible: Rect2 = viewport.get_visible_rect()
	if not OS.has_feature("android"):
		return visible
	return convert_area(Rect2(DisplayServer.get_display_safe_area()), DisplayServer.window_get_size(), visible)


static func convert_area(safe: Rect2, window: Vector2, visible: Rect2) -> Rect2:
	if not safe.has_area() or window.x <= 0.0 or window.y <= 0.0:
		return visible
	var ratio: Vector2 = visible.size / window
	return Rect2(visible.position + safe.position * ratio, safe.size * ratio).intersection(visible)

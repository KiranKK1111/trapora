class_name ThornPainter
extends RefCounted
## Draws a thorn. All deadly plants share this shape and its colours, so danger is easy to recognise.


static func add(batch: PolygonBatch, theme: WorldTheme, foot: Vector2, bend: Vector2, tip: Vector2, width: float) -> void:
	var outline: PackedVector2Array = OrganicShape.tapered(foot, bend, tip, width, 0.8, 8)
	batch.add_shape(outline, OrganicShape.vertical_gradient(outline, theme.thorn_tip, theme.thorn_base, tip.y + 6.0, foot.y))
	batch.add_line(bend.lerp(tip, 0.1) - Vector2(width * 0.14, 0.0), tip, theme.thorn_tip.lightened(0.45), 1.8)

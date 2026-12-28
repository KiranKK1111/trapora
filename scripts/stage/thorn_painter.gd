class_name ThornPainter
extends RefCounted
## Draws a thorn. All deadly plants share this shape and its colours, so danger is easy to recognise.

const STEPS: int = 8


## A round thorn: the light comes from the upper right, one side lies in the shade.
static func add(batch: PolygonBatch, theme: WorldTheme, foot: Vector2, bend: Vector2, tip: Vector2, width: float) -> void:
	var outline: PackedVector2Array = OrganicShape.tapered(foot, bend, tip, width, 0.8, STEPS)
	var count: int = outline.size()
	@warning_ignore("integer_division")
	var half: int = count / 2
	var middle := PackedVector2Array()
	for index: int in half:
		middle.append(outline[index].lerp(outline[count - 1 - index], 0.56 if outline[0].x < outline[count - 1].x else 0.44))
	for side: int in 2:
		var edge := PackedVector2Array()
		for index: int in half:
			edge.append(outline[index] if side == 0 else outline[count - 1 - index])
		var is_lit: bool = edge[0].x > middle[0].x
		for index: int in half - 1:
			var colors := PackedColorArray()
			for corner: Vector2i in [Vector2i(index, 0), Vector2i(index + 1, 0), Vector2i(index + 1, 1), Vector2i(index, 1)]:
				var share: float = pow(float(corner.x) / (half - 1), 0.8)
				# Dark wood below, and a tip that glows like hot iron: danger has the same colour in every world.
				var hot: float = pow(share, 1.7)
				var color: Color = theme.thorn_base.darkened(0.25).lerp(WorldLight.EMBER, hot)
				if corner.y == 1:
					color = color.lightened(0.1 * (1.0 - hot)).lerp(WorldLight.EMBER_CORE, hot)
				else:
					color = color.darkened((0.2 if is_lit else 0.52) * (1.0 - hot))
				colors.append(color)
			batch.add_shaded(PackedVector2Array([edge[index], edge[index + 1], middle[index + 1], middle[index]]), colors)

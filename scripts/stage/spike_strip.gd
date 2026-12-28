class_name SpikeStrip
extends Node2D
## A row of thorns. The deadly area is smaller than the drawing, so near misses survive.

const THORNS_PER_CELL: int = 3

var _width: float
var _theme: WorldTheme


func _init(cells: Rect2i, theme: WorldTheme) -> void:
	var area: Rect2 = Playfield.to_pixels(cells)
	_width = area.size.x
	_theme = theme
	material = WorldLight.get_paint()
	# The glow of the tips lies on the air above them.
	var glow: Sprite2D = SoftGlow.create(Vector2(_width * 0.5 - SpikeShape.HIT_INSET.x, 6.0), 1.0, WorldLight.EMBER, 0.2)
	glow.scale = Vector2(_width + 110.0, 120.0) / SoftGlow.DOT.get_width()
	glow.show_behind_parent = false
	add_child(glow)
	position = SpikeShape.get_deadly_area(cells).position


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = roundi(position.x)
	var base: float = SpikeShape.THORN_HEIGHT - SpikeShape.HIT_INSET.y
	var batch := PolygonBatch.new()
	var spacing: float = float(Playfield.CELL) / THORNS_PER_CELL
	for index: int in roundi(_width / spacing):
		var foot := Vector2((index + 0.5) * spacing - SpikeShape.HIT_INSET.x, base + 4.0)
		var height: float = SpikeShape.THORN_HEIGHT * rng.randf_range(0.82, 1.06)
		var lean: float = rng.randf_range(-7.0, 7.0)
		ThornPainter.add(batch, _theme, foot, foot + Vector2(-lean, -height * 0.55), foot + Vector2(lean, -height - 4.0), spacing * 1.05)
	var vine := PackedVector2Array()
	for step: int in roundi(_width / 10.0) + 1:
		var x: float = step * 10.0
		vine.append(Vector2(minf(x, _width) - SpikeShape.HIT_INSET.x, base - 5.0 - 4.0 * sin(x * 0.11)))
	batch.add_polyline(vine, _theme.thorn_base.darkened(0.45), 10.0)
	batch.add_polyline(Transform2D(0.0, Vector2(0.0, -1.5)) * vine, _theme.thorn_base, 5.5)
	batch.add_polyline(Transform2D(0.0, Vector2(0.0, -3.2)) * vine, _theme.thorn_base.lightened(0.28), 1.8)
	batch.draw_on(self)

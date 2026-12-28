class_name DecorTreasury
extends RefCounted
## Things made of squares, for the world of pixels. Every painter stands on the origin and grows upwards.

const PIXEL: float = 9.0
## Drawn with one letter per pixel: a accent, m mushroom, c cover, h cover highlight, s stone, y yellow, w white.
const PIXEL_FLOWER: Array[String] = ["..aa..", ".ayya.", ".ayya.", "..aa..", "..c...", "c.c.c.", ".ccc..", "..c..."]
const PIXEL_BUSH: Array[String] = ["...hhh...", "..hhhhc..", ".hhmhhcc.", "hhhhhccmc", "hmhhccccc", "ccccccccc"]
const PIXEL_CRATE: Array[String] = ["yyyyyy", "ysaasy", "yasasy", "yaassy", "ysaasy", "yyyyyy"]


static func add_pixel_flower(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_FLOWER)


static func add_pixel_bush(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_BUSH)


static func add_pixel_crate(batch: PolygonBatch, theme: WorldTheme, _size: float, _rng: RandomNumberGenerator) -> void:
	_add_pixels(batch, theme, PIXEL_CRATE)


static func _add_pixels(batch: PolygonBatch, theme: WorldTheme, rows: Array[String]) -> void:
	var paints: Dictionary[String, Color] = { "a": theme.accent, "m": theme.mushroom, "c": theme.cover, "h": theme.cover_highlight, "s": theme.stone, "y": Color("ffd257"), "w": Color.WHITE }
	for row: int in rows.size():
		for column: int in rows[row].length():
			var key: String = rows[row][column]
			if key != ".":
				_add_box(batch, Vector2((column - rows[row].length() * 0.5 + 0.5) * PIXEL, (row - rows.size() + 1) * PIXEL), PIXEL + 0.5, PIXEL + 0.5, paints[key])


## A rectangle standing on [param foot].
static func _add_box(batch: PolygonBatch, foot: Vector2, wide: float, high: float, tint: Color) -> void:
	batch.add([foot + Vector2(-wide * 0.5, 0.0), foot + Vector2(-wide * 0.5, -high), foot + Vector2(wide * 0.5, -high), foot + Vector2(wide * 0.5, 0.0)], tint)

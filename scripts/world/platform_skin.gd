class_name PlatformSkin
extends Node2D
## Draws an earth block with a mossy top. Purely visual: it never changes where the player can stand.

const BLEED: float = 2000.0
## Details beyond this distance from the block are never visible.
const DETAIL_MARGIN: float = 500.0
## Small islands stay bare, so their edges are easy to judge.
const MIN_DECOR_WIDTH: float = 200.0
## Size of one cell of the grounds that are drawn instead of baked.
const GROUND_CELLS: Dictionary[WorldTheme.Ground, Vector2] = {
	WorldTheme.Ground.COMBS: Vector2(48.0, 42.0), WorldTheme.Ground.PIXELS: Vector2(30.0, 30.0),
}

## The colours of one world on one sheet, shared by all of its blocks.
static var _paints: Dictionary[String, ShaderMaterial] = {}

var _size: Vector2
var _theme: WorldTheme
var _rng := RandomNumberGenerator.new()
var _seed: int
var _left: float
var _right: float
var _bottom: float
var _is_floating: bool
var _bare_sides: Array[bool]


## [param open_sides] tells for left, right and bottom whether the block continues past the playfield.
## [param bare_sides] tells for left and right whether there is nothing beside it.
## [param thorny] lists the stretches with thorns, each from x to y. Decoration would hide them.
## A block that is [param resting] stands on another one, so nothing hangs from it.
func _init(size: Vector2, theme: WorldTheme, skin_seed: int, open_sides: Array[bool], resting: bool,
		bare_sides: Array[bool] = [false, false], thorny: Array[Vector2] = []) -> void:
	_bare_sides = bare_sides
	material = WorldLight.get_ground_paint()
	_size = size
	_theme = theme
	_seed = skin_seed
	_left = -BLEED if open_sides[0] else 0.0
	_right = size.x + BLEED if open_sides[1] else size.x
	_is_floating = not open_sides[2] and not resting
	_bottom = size.y + BLEED if open_sides[2] else size.y
	if size.x >= MIN_DECOR_WIDTH:
		add_child(PlatformDecor.new(maxf(_left, -DETAIL_MARGIN), minf(_right, _size.x + DETAIL_MARGIN), theme, skin_seed, thorny))
	add_child(PlatformBody.new(_get_outline(), theme, skin_seed))
	if theme.ground != WorldTheme.Ground.PIXELS:
		add_child(PlatformTurf.new(maxf(_left, -DETAIL_MARGIN), minf(_right, _size.x + DETAIL_MARGIN), theme))


## How far the block is from an x position, 0 above or below the block.
func get_distance(x: float) -> float:
	return maxf(maxf(position.x - x, x - position.x - _size.x), 0.0)


static func get_paint(theme: WorldTheme, use: StringName, create: Callable) -> ShaderMaterial:
	var key: String = "%s/%s" % [theme.id, use]
	if not _paints.has(key):
		_paints[key] = create.call(theme)
		_paints[key].set_shader_parameter(&"play", 1.0)
	return _paints[key]


## The side view of the block. Islands have an uneven lower side.
func _get_outline() -> PackedVector2Array:
	_rng.seed = _seed
	if not _is_floating:
		return [Vector2(_left, 0.0), Vector2(_right, 0.0), Vector2(_right, _bottom), Vector2(_left, _bottom)]
	var outline := PackedVector2Array([Vector2(_left, 0.0), Vector2(_right, 0.0), Vector2(_right, _bottom - 20.0)])
	var underside: PackedVector2Array = OrganicShape.wavy_line(_rng, _left + 10.0, _right - 10.0, _bottom - 9.0, _bottom + 5.0, 42.0)
	underside.reverse()
	outline.append_array(underside)
	outline.append(Vector2(_left, _bottom - 20.0))
	return outline


func _draw() -> void:
	_rng.seed = _seed
	if _is_floating:
		_draw_roots()
	if GROUND_CELLS.has(_theme.ground):
		_draw_masonry()
	_draw_edges()
	if _theme.ground == WorldTheme.Ground.PIXELS:
		_draw_cover()


## Honeycombs and pixels. The pattern fades with the depth.
func _draw_masonry() -> void:
	var batch := PolygonBatch.new()
	var from: float = maxf(_left, -DETAIL_MARGIN)
	var to: float = minf(_right, _size.x + DETAIL_MARGIN)
	var depth: float = minf(_bottom - (14.0 if _is_floating else 0.0), 236.0)
	var cell: Vector2 = GROUND_CELLS[_theme.ground]
	for row: int in ceili((depth - 24.0) / cell.y):
		var y: float = 24.0 + row * cell.y
		var fade: float = 1.0 - y / 262.0
		var x: float = floorf(from / cell.x) * cell.x - (cell.x * 0.5 if row % 2 == 1 and _theme.ground != WorldTheme.Ground.PIXELS else 0.0)
		while x < to:
			var part := Rect2(x + 2.0, y + 2.0, cell.x - 4.0, cell.y - 4.0).intersection(Rect2(from, 0.0, to - from, depth))
			x += cell.x
			if part.size.x > 8.0 and part.size.y > 5.0:
				_add_piece(batch, part, fade)
	batch.draw_on(self)


func _add_piece(batch: PolygonBatch, part: Rect2, fade: float) -> void:
	var light: float = _rng.randf()
	var tint := Color(_theme.stone.lerp(_theme.body_top, 0.25 + 0.5 * light), 0.9 * fade)
	match _theme.ground:
		WorldTheme.Ground.COMBS:
			if part.size.x < 40.0 or part.size.y < 38.0:
				return
			batch.add(OrganicShape.ellipse(part.get_center(), Vector2.ONE * 25.0, PI / 6.0, 6), tint)
			batch.add(OrganicShape.ellipse(part.get_center(), Vector2.ONE * 18.0, PI / 6.0, 6), Color(_theme.accent if light < 0.4 else _theme.body_bottom, 0.65 * fade))
		WorldTheme.Ground.PIXELS:
			if light < 0.5:
				batch.add(_get_corners(part.grow(2.0)), Color(_theme.stone if light < 0.25 else _theme.body_bottom, 0.4 * fade))


func _get_corners(part: Rect2) -> PackedVector2Array:
	return [part.position, Vector2(part.end.x, part.position.y), part.end, Vector2(part.position.x, part.end.y)]


## Light along the sides makes the block look solid.
func _draw_edges() -> void:
	var depth: float = minf(_bottom - 14.0, 190.0)
	var batch := PolygonBatch.new()
	for side: float in [0.0, 1.0]:
		var x: float = _left if side == 0.0 else _right
		if not _bare_sides[int(side)]:
			continue
		var inward: float = 15.0 if side == 0.0 else -15.0
		var light: Color = _theme.stone.lightened(0.25) if side == 1.0 else _theme.body_bottom
		batch.add_shape(PackedVector2Array([Vector2(x, 4.0), Vector2(x + inward, 4.0), Vector2(x + inward, depth), Vector2(x, depth)]),
				PackedColorArray([Color(light, 0.6), Color(light, 0.0), Color(light, 0.0), Color(light, 0.0)]))
	batch.draw_on(self)


func _draw_cover() -> void:
	var lower: PackedVector2Array = OrganicShape.wavy_line(_rng, _left - 4.0, _right + 4.0, 11.0, 27.0, 24.0)
	lower.reverse()
	var outline := PackedVector2Array([Vector2(_left - 4.0, 3.0), Vector2(_left + 2.0, -3.0), Vector2(_right - 2.0, -3.0), Vector2(_right + 4.0, 3.0)])
	outline.append_array(lower)
	draw_polygon(outline, OrganicShape.vertical_gradient(outline, _theme.cover_highlight, _theme.cover, -3.0, 16.0))
	draw_line(Vector2(_left + 1.0, -1.5), Vector2(_right - 1.0, -1.5), _theme.cover_highlight.lightened(0.25), 3.0)


func _draw_roots() -> void:
	for index: int in roundi(_size.x / 48.0):
		var start := Vector2(_rng.randf_range(14.0, _size.x - 14.0), _size.y - 12.0)
		var end: Vector2 = start + Vector2(_rng.randf_range(-14.0, 14.0), _rng.randf_range(18.0, 40.0))
		var bend := Vector2(end.x + _rng.randf_range(-12.0, 12.0), (start.y + end.y) * 0.5)
		draw_colored_polygon(OrganicShape.tapered(start, bend, end, 6.0, 1.5, 6), _theme.roots)

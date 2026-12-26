class_name PlatformSkin
extends Node2D
## Draws an earth block with a mossy top. Purely visual: it never changes where the player can stand.

const BLEED: float = 2000.0
const DEPTH_FADE: float = 260.0
## Details beyond this distance from the block are never visible.
const DETAIL_MARGIN: float = 500.0
## Small islands stay bare, so their edges are easy to judge.
const MIN_DECOR_WIDTH: float = 200.0
const SWAY: Shader = preload("res://shaders/sway.gdshader")

static var _wind: ShaderMaterial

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
	_size = size
	_theme = theme
	_seed = skin_seed
	_left = -BLEED if open_sides[0] else 0.0
	_right = size.x + BLEED if open_sides[1] else size.x
	_is_floating = not open_sides[2] and not resting
	_bottom = size.y + BLEED if open_sides[2] else size.y
	var plants := PlatformPlants.new(maxf(_left, -DETAIL_MARGIN), minf(_right, _size.x + DETAIL_MARGIN), theme, skin_seed)
	if _wind == null:
		_wind = ShaderMaterial.new()
		_wind.shader = SWAY
	plants.material = _wind
	add_child(plants)
	if size.x >= MIN_DECOR_WIDTH:
		add_child(PlatformDecor.new(maxf(_left, -DETAIL_MARGIN), minf(_right, _size.x + DETAIL_MARGIN), theme, skin_seed, thorny))


func _draw() -> void:
	_rng.seed = _seed
	if _is_floating:
		_draw_roots()
	_draw_body()
	_draw_strata()
	_draw_stones()
	_draw_edges()
	_draw_cover()


func _draw_body() -> void:
	var outline := PackedVector2Array([Vector2(_left, 0.0), Vector2(_right, 0.0)])
	if _is_floating:
		var underside: PackedVector2Array = OrganicShape.wavy_line(_rng, _left + 10.0, _right - 10.0, _bottom - 9.0, _bottom + 5.0, 42.0)
		underside.reverse()
		outline.append(Vector2(_right, _bottom - 20.0))
		outline.append_array(underside)
		outline.append(Vector2(_left, _bottom - 20.0))
	elif _bottom <= DEPTH_FADE:
		outline.append_array(PackedVector2Array([Vector2(_right, _bottom), Vector2(_left, _bottom)]))
	else:
		outline.append_array(PackedVector2Array([Vector2(_right, DEPTH_FADE), Vector2(_left, DEPTH_FADE)]))
		draw_rect(Rect2(_left, DEPTH_FADE, _right - _left, _bottom - DEPTH_FADE), _theme.body_bottom)
	var fade: float = minf(_bottom, DEPTH_FADE)
	draw_polygon(outline, OrganicShape.vertical_gradient(outline, _theme.body_top, _theme.body_bottom, 0.0, fade))


## Wavy layers of earth, each a little darker or lighter than the one above.
func _draw_strata() -> void:
	if _is_floating:
		return
	var from: float = maxf(_left, -DETAIL_MARGIN)
	var to: float = minf(_right, _size.x + DETAIL_MARGIN)
	var batch := PolygonBatch.new()
	for layer: int in 3:
		var y: float = 66.0 + layer * 62.0
		if y + 40.0 > _bottom:
			break
		var tint: Color = Color(_theme.stone, 0.13) if layer % 2 == 0 else Color(_theme.body_bottom, 0.3)
		var steps: int = maxi(ceili((to - from) / 40.0), 1)
		var last := Vector2.ZERO
		for step: int in steps + 1:
			var x: float = lerpf(from, to, float(step) / steps)
			var top: float = y + 9.0 * sin((x + _seed % 900) * 0.013 + layer * 2.0) + 4.0 * sin(x * 0.041)
			if step > 0:
				batch.add(PackedVector2Array([last, Vector2(x, top), Vector2(x, top + 30.0), last + Vector2(0.0, 30.0)]), tint)
			last = Vector2(x, top)
	batch.draw_on(self)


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


func _draw_stones() -> void:
	var from: float = maxf(_left, -DETAIL_MARGIN)
	var width: float = minf(_right, _size.x + DETAIL_MARGIN) - from
	var depth: float = minf(_bottom, 230.0)
	var batch := PolygonBatch.new()
	for index: int in roundi(width * depth / 9000.0):
		var center := Vector2(from + _rng.randf_range(26.0, width - 26.0), _rng.randf_range(38.0, depth - 14.0))
		var radii := Vector2(_rng.randf_range(7.0, 19.0), _rng.randf_range(5.0, 10.0))
		var tilt: float = _rng.randf_range(-0.4, 0.4)
		var fade: float = 1.0 - center.y / (depth * 1.25)
		batch.add(OrganicShape.ellipse(center, radii, tilt, 14), Color(_theme.stone, 0.75 * fade))
		batch.add(OrganicShape.ellipse(center - Vector2(1.0, radii.y * 0.35), radii * Vector2(0.7, 0.4), tilt, 12),
				Color(_theme.stone.lightened(0.18), 0.6 * fade))
		if index % 6 == 2:
			_add_gem(batch, center + Vector2(_rng.randf_range(-30.0, 30.0), 20.0), fade)
	batch.draw_on(self)


func _add_gem(batch: PolygonBatch, at: Vector2, fade: float) -> void:
	batch.add(OrganicShape.ellipse(at, Vector2(20.0, 20.0), 0.0, 16), Color(_theme.accent, 0.1 * fade))
	batch.add(PackedVector2Array([at + Vector2(0.0, -8.0), at + Vector2(6.0, 0.0), at + Vector2(0.0, 8.0), at + Vector2(-6.0, 0.0)]), Color(_theme.accent, 0.8 * fade))
	batch.add(PackedVector2Array([at + Vector2(0.0, -8.0), at + Vector2(0.0, 1.0), at + Vector2(-6.0, 0.0)]), Color(_theme.accent.lightened(0.55), 0.8 * fade))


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

class_name PlatformDecor
extends Node2D
## Places decorations along the top of a platform.

const SPACING: float = 150.0
const EDGE: float = 46.0
## Decoration stays in the background, so the paths remain easy to read.
const TINT := Color(0.86, 0.86, 0.92)

var _from: float
var _to: float
var _theme: WorldTheme
var _seed: int
var _clear: Array[Vector2]


## [param clear] lists stretches, each from x to y, that stay empty because of the thorns in them.
func _init(from: float, to: float, theme: WorldTheme, decor_seed: int, clear: Array[Vector2]) -> void:
	_from = from
	_to = to
	_theme = theme
	_seed = decor_seed
	_clear = clear
	show_behind_parent = true
	modulate = TINT


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 5
	var batch := PolygonBatch.new()
	var last: int = -1
	var x: float = _from + EDGE + rng.randf_range(0.0, SPACING * 0.6)
	while x < _to - EDGE:
		var covered: Vector2 = _find_clear(x)
		if covered != Vector2.ZERO:
			x = covered.y + EDGE * 2.0
			continue
		var choice: int = rng.randi_range(0, DecorPainter.VARIETY - 1)
		if choice == last:
			choice = (choice + 1) % DecorPainter.VARIETY
		last = choice
		batch.transform = Transform2D(0.0, Vector2(1.0 if rng.randf() < 0.5 else -1.0, 1.0), 0.0, Vector2(x, 0.0))
		DecorPainter.add(batch, _theme, choice, rng.randf_range(0.7, 1.12), rng)
		x += SPACING * rng.randf_range(0.6, 1.7)
	batch.draw_on(self)


func _find_clear(x: float) -> Vector2:
	for stretch: Vector2 in _clear:
		if x > stretch.x - EDGE * 1.6 and x < stretch.y + EDGE * 1.6:
			return stretch
	return Vector2.ZERO

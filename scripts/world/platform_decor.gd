class_name PlatformDecor
extends Node2D
## Places decorations along the top of a platform.

const SPACING: float = 150.0
const EDGE: float = 46.0

var _from: float
var _to: float
var _theme: WorldTheme
var _seed: int
var _clear: Array[Vector2]
var _pictures: SpriteBatch
var _shapes := PolygonBatch.new()


## [param clear] lists stretches, each from x to y, that stay empty because of the thorns in them.
func _init(from: float, to: float, theme: WorldTheme, decor_seed: int, clear: Array[Vector2]) -> void:
	_from = from
	_to = to
	_theme = theme
	_seed = decor_seed
	_clear = clear
	show_behind_parent = true
	_pictures = SpriteBatch.new(&"plants")
	_pictures.material = PlatformSkin.get_paint(theme, &"plants", DecorPainter.create_paint)
	_pictures.show_behind_parent = true
	add_child(_pictures)
	_plant()


func _draw() -> void:
	_shapes.draw_on(self)


func _plant() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 5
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
		DecorPainter.add(_shapes, _pictures, _theme, choice, x, rng.randf_range(0.7, 1.12), rng)
		x += SPACING * rng.randf_range(0.6, 1.7)


func _find_clear(x: float) -> Vector2:
	for stretch: Vector2 in _clear:
		if x > stretch.x - EDGE * 1.6 and x < stretch.y + EDGE * 1.6:
			return stretch
	return Vector2.ZERO

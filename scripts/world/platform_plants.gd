class_name PlatformPlants
extends Node2D
## Grass and small flowers along the top of a platform. Bent by the wind shader.

const BLADE_SPACING: float = 11.0
const TALLEST: float = 21.0

var _from: float
var _to: float
var _theme: WorldTheme
var _seed: int


func _init(from: float, to: float, theme: WorldTheme, plant_seed: int) -> void:
	_from = from
	_to = to
	_theme = theme
	_seed = plant_seed


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var batch := PolygonBatch.new()
	var x: float = _from + 5.0
	while x < _to - 5.0:
		var height: float = rng.randf_range(5.0, 13.0)
		var color: Color = _theme.cover.lerp(_theme.cover_highlight, rng.randf())
		batch.add_blade(x, rng.randf_range(-4.0, 4.0), height, rng.randf_range(4.0, 6.0), color, height / TALLEST)
		if rng.randf() < 0.035:
			_add_flower(batch, x, rng.randf_range(15.0, TALLEST))
		x += BLADE_SPACING * rng.randf_range(0.6, 1.5)
	batch.draw_on(self)


func _add_flower(batch: PolygonBatch, x: float, height: float) -> void:
	batch.add_blade(x, 0.0, height, 2.5, _theme.cover, height / TALLEST)
	batch.add(OrganicShape.ellipse(Vector2(x, -height), Vector2(3.4, 3.4), 0.0, 10), _theme.cover_highlight.lightened(0.45), Vector2(0.0, height / TALLEST))

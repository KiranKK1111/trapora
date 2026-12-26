class_name GlimmerField
extends Node2D
## All glimmers of a level in one node, which draws them in two batches.

const STAR: Texture2D = preload("res://assets/ui/glimmer.svg")
const HALO: Texture2D = preload("res://resources/effects/soft_dot.tres")
const LIGHT: Shader = preload("res://shaders/glimmer.gdshader")
const STAR_SIZE := Vector2(42.0, 42.0)
const HALO_SIZE := Vector2(58.0, 58.0)
const HALO_COLOR := Color(1.0, 0.76, 0.3, 0.55)

var _centers: Array[Vector2] = []
var _taken: Dictionary[int, bool] = {}


func _init(cells: Array[Vector2i]) -> void:
	name = "Glimmers"
	var light := ShaderMaterial.new()
	light.shader = LIGHT
	material = light
	for cell: Vector2i in cells:
		_centers.append((Vector2(cell) + Vector2(0.5, 0.5)) * Playfield.CELL)


## Removes a glimmer and returns where it was.
func take(index: int) -> Vector2:
	_taken[index] = true
	queue_redraw()
	return _centers[index]


func _draw() -> void:
	_draw_all(HALO, HALO_SIZE, HALO_COLOR)
	_draw_all(STAR, STAR_SIZE, Color.WHITE)


func _draw_all(texture: Texture2D, size: Vector2, color: Color) -> void:
	for index: int in _centers.size():
		if not _taken.has(index):
			draw_texture_rect(texture, Rect2(_centers[index] - size * 0.5, size), false, color)

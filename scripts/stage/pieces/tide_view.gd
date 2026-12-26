class_name TideView
extends PieceView
## A sea of fire with a bright skin. It boils before it rises.

const STEP: float = 44.0
## Only the part around the screen is drawn.
const REACH: float = 1500.0
const DEPTH: float = 520.0
## The same in every world. In the colors of a cold one it would look like water, and people swim in water.
const HOT := Color(1.0, 0.48, 0.1)
const DEEP := Color(0.5, 0.05, 0.07)


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2


func _draw() -> void:
	var tide: TideModel = model
	var middle: float = get_viewport().get_canvas_transform().affine_inverse().origin.x + get_viewport_rect().size.x * 0.4 - position.x
	var from: float = maxf(snappedf(middle - REACH, STEP), -STEP * 20.0)
	var to: float = minf(middle + REACH, model.rect.size.x + STEP * 20.0)
	var share: float = tide.get_share()
	var is_boiling: bool = share >= TideModel.LOW and share < TideModel.HIGH
	var swell: float = 13.0 if is_boiling else 7.0
	var bands: Array[Vector3] = [Vector3(0.0, 0.92, 0.0), Vector3(16.0, 0.95, 0.35), Vector3(62.0, 1.0, 0.75)]
	var batch := PolygonBatch.new()
	for band: int in bands.size():
		var look: Vector3 = bands[band]
		var color: Color = HOT.lightened(0.6).lerp(HOT, minf(look.z * 2.4, 1.0)).lerp(DEEP, maxf(look.z - 0.4, 0.0) * 1.5)
		var x: float = from
		while x < to:
			batch.add(PackedVector2Array([Vector2(x, look.x + _wave(x, band, swell)), Vector2(x + STEP + 0.5, look.x + _wave(x + STEP, band, swell)),
					Vector2(x + STEP + 0.5, DEPTH), Vector2(x, DEPTH)]), Color(color, look.y))
			x += STEP
	for index: int in 26 if is_boiling else 9:
		var life: float = fposmod(_time * (0.9 + 0.13 * (index % 5)) + index * 0.37, 1.0)
		var at: float = from + fposmod(index * 211.0 + floorf(_time * 0.9 + index * 0.37) * 137.0, to - from)
		var size: float = (6.0 + index % 4 * 3.0) * sin(life * PI)
		batch.add(OrganicShape.ellipse(Vector2(at, 6.0 - life * (76.0 if is_boiling else 30.0)), Vector2(size, size), 0.0, 10), Color(HOT.lightened(0.45), 0.9))
	batch.draw_on(self)


func _wave(x: float, band: int, swell: float) -> float:
	return sin((x + position.x) * 0.011 + _time * (2.0 + band * 0.4) + band * 1.9) * swell + sin((x + position.x) * 0.027 - _time * 3.1 + band) * swell * 0.4

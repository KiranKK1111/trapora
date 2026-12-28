class_name VortexView
extends PieceView
## The ground gives way under the player: cracks run out, the earth breaks into a dark hole with a ragged rim, stones
## fall into it and dust rises. Nothing turns and nothing glows: it is a hole, and it leads somewhere else.

const OPEN_TIME: float = 0.45
const SIZE: float = 150.0
## Seen at an angle, a round hole is a flat oval.
const FLAT: float = 0.36
const RIM_POINTS: int = 40
const CRACKS: int = 7
const STONES: int = 10
const DARK := Color("050308")


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2


func _draw() -> void:
	var vortex: VortexModel = model
	if not (vortex.is_open and vortex.is_present):
		return
	var share: float = minf(vortex.time / OPEN_TIME, 1.0)
	var grown: float = 1.0 - pow(1.0 - share, 3.0)
	var size: float = SIZE * grown
	var center := Vector2(model.rect.size.x * 0.5, model.rect.size.y - 26.0)
	var earth: Color = _theme.stone.darkened(0.45)
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(0.0, center)
	# Cracks run out over the ground before the hole is whole.
	for crack: int in CRACKS:
		var way := Vector2.from_angle(TAU * (crack + 0.37 * sin(crack * 5.1)) / CRACKS)
		var points := PackedVector2Array()
		for step: int in 5:
			var far: float = size * (0.9 + 0.22 * step * (0.7 + 0.3 * sin(crack * 2.3)))
			points.append((way * far + way.orthogonal() * 9.0 * sin(crack * 3.0 + step * 2.1)) * Vector2(1.0, FLAT))
		batch.add_polyline(points, Color(DARK, 0.75), 3.0)
	# The broken rim, the wall on the far side, which still catches light, and the dark below.
	batch.add(_get_rim(size * 1.1, 0.1), earth.darkened(0.25))
	batch.add(_get_rim(size, 0.07), earth.lightened(0.08))
	batch.add_shape(_get_rim(size * 0.95, 0.05, Vector2(0.0, size * 0.07)), _shade(earth.darkened(0.55), DARK, size))
	batch.add(_get_rim(size * 0.8, 0.04, Vector2(0.0, size * 0.13)), DARK)
	batch.draw_on(self)
	# Stones and clods slide over the edge and fall.
	for stone: int in STONES:
		var age: float = fposmod(vortex.time * (0.9 + 0.07 * stone) + stone * 0.41, 1.0)
		var from: Vector2 = Vector2.from_angle(TAU * stone / STONES + 0.6) * size * Vector2(0.96, FLAT)
		var at: Vector2 = center + from.lerp(from * 0.55, age) + Vector2(0.0, 150.0 * age * age)
		var dim: float = (1.0 - age) * grown
		draw_circle(at, (2.0 + 2.5 * absf(sin(stone * 1.7))) * (1.0 - 0.5 * age), Color(earth.lightened(0.2), dim))
	# Dust rises from the rim while it breaks.
	var dust: float = sin(clampf(vortex.time / 1.2, 0.0, 1.0) * PI)
	for puff: int in 6:
		var side: float = (puff - 2.5) / 2.5
		_draw_soft(center + Vector2(side * size * 1.05, -14.0 - 46.0 * vortex.time * (0.6 + 0.4 * absf(side))), Vector2(46.0, 30.0) * (0.7 + vortex.time), Color(0.78, 0.74, 0.68, 0.3 * dust))


## The edge of the hole: an oval with teeth, which stay where they are.
func _get_rim(size: float, rough: float, shift: Vector2 = Vector2.ZERO) -> PackedVector2Array:
	var rim := PackedVector2Array()
	for index: int in RIM_POINTS:
		var jag: float = 1.0 + rough * sin(index * 2.9) + rough * 0.6 * sin(index * 7.3 + 1.0)
		rim.append(Vector2.from_angle(TAU * index / RIM_POINTS) * size * jag * Vector2(1.0, FLAT) + shift)
	return rim


## Light on the far wall, at the top of the oval, and none on the near one.
func _shade(lit: Color, dark: Color, size: float) -> PackedColorArray:
	var colors := PackedColorArray()
	for index: int in RIM_POINTS:
		var up: float = -Vector2.from_angle(TAU * index / RIM_POINTS).y
		colors.append(dark.lerp(lit, smoothstep(-0.2, 0.9, up) * minf(size / 60.0, 1.0)))
	return colors

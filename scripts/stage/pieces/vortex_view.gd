class_name VortexView
extends PieceView
## A turning hole in the picture that opens under the player and swallows the light.

const ARMS: int = 7
const RINGS: int = 14
const OPEN_TIME: float = 0.35
const SIZE: float = 150.0

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 2
	_glow = _create_glow(model.rect.size * 0.5, 620.0, Color("b06aff"), 0.8)
	add_child(_glow)


func _draw() -> void:
	var vortex: VortexModel = model
	_glow.visible = vortex.is_open and vortex.is_present
	if not _glow.visible:
		return
	var share: float = minf(vortex.time / OPEN_TIME, 1.0)
	var size: float = SIZE * (1.0 - pow(1.0 - share, 3.0)) * (1.0 + 0.04 * sin(_time * 9.0))
	_glow.scale = Vector2.ONE * (0.3 + share) * 4.0
	var center := Vector2(model.rect.size.x * 0.5, model.rect.size.y - 26.0)
	var batch := PolygonBatch.new()
	batch.transform = Transform2D(0.0, Vector2(1.0, 0.62), 0.0, center)
	for ring: int in RINGS:
		batch.add(OrganicShape.ellipse(Vector2.ZERO, Vector2.ONE * size * (1.0 - ring * 0.62 / RINGS), 0.0, 40), Color("7a3cf0").lerp(Color("0a0418"), ring / (RINGS - 1.0)) * Color(1.0, 1.0, 1.0, 0.16 + ring * 0.05))
	for arm: int in ARMS:
		for index: int in 9:
			var from: float = index / 9.0
			var to: float = (index + 1) / 9.0
			var angle: float = TAU * arm / ARMS - vortex.time * 7.0
			batch.add_line(Vector2.from_angle(angle + from * 2.6) * size * (1.0 - from), Vector2.from_angle(angle + to * 2.6) * size * (1.0 - to),
					Color("ff8af0").lerp(Color("8ae8ff"), arm / float(ARMS - 1)) * Color(1.0, 1.0, 1.0, 0.85 * (1.0 - from)), 9.0 * (1.0 - from) + 1.0)
	batch.draw_on(self)

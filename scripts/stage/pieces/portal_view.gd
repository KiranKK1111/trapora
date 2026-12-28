class_name PortalView
extends PieceView
## The door of a lift between two places: a ring of old stones with a slowly turning whirl in it.

const OPENING := Vector2(27.0, 47.0)

var _flash: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(model.rect.size * 0.5, 300.0, theme.accent, 0.5))


func sync(delta: float) -> void:
	_flash = 1.0 if (model as PortalModel).rest > PortalModel.REST_TIME * 0.8 else move_toward(_flash, 0.0, delta * 2.0)
	super(delta)


func _draw() -> void:
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var middle: Vector2 = foot - Vector2(0.0, OPENING.y + 4.0)
	var batch := PolygonBatch.new()
	batch.add(OrganicShape.ellipse(middle, OPENING + Vector2.ONE * 3.0, 0.0, 36), _theme.accent.darkened(0.62))
	batch.draw_on(self)
	# Light is drawn into the middle along bent arms.
	batch = PolygonBatch.new()
	batch.transform = Transform2D(0.0, OPENING, 0.0, middle)
	for arm: int in 7:
		var points := PackedVector2Array()
		for step: int in 13:
			var share: float = step / 12.0
			points.append(Vector2.from_angle(TAU * arm / 7.0 - _time * 2.4 + share * 3.4) * (1.0 - share))
		for step: int in 12:
			var share: float = step / 12.0
			for width: float in [0.3, 0.12]:
				batch.add_line(points[step], points[step + 1], Color(_theme.accent.lerp(Color.WHITE, share * 0.7 + (0.25 if width < 0.2 else 0.0)), 0.3 * sin(PI * minf(share + 0.15, 1.0)) + 0.1), width * (1.0 - share * 0.6))
	batch.draw_on(self)
	_draw_soft(middle, OPENING * 0.75, Color(_theme.accent.lerp(Color.WHITE, 0.75), 0.95))
	batch = PolygonBatch.new()
	batch.add(OrganicShape.ellipse(middle, OPENING * (0.4 + _flash), 0.0, 24), Color(1.0, 1.0, 1.0, 0.8 * _flash))
	batch.draw_on(self)
	Sculpture.draw(self, &"arches", 2, Transform2D(0.0, foot), 50.0, _theme.door_frame.lerp(_theme.stone, 0.6).lightened(0.35))
	# Three gems at a time light up, and run around the frame.
	for index: int in 10:
		if (index + int(_time * 7.0)) % 5 == 0:
			var lamp: Vector2 = middle + Vector2.from_angle(TAU * index / 10.0) * Vector2(32.7, 53.0)
			_draw_soft(lamp, Vector2(16.0, 16.0), Color(_theme.accent.lightened(0.5), 1.0))

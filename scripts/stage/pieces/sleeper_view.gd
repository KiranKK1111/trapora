class_name SleeperView
extends PieceView
## Ground like any other. Then it opens its eyes and stands up.

const LEG_WIDTH: float = 46.0

var _blink: float = 0.0


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	var open_sides: Array[bool] = [false, false, false]
	var skin := PlatformSkin.new(model.rect.size, theme, roundi(position.x), open_sides, true, [false, true])
	skin.show_behind_parent = true
	add_child(skin)


func sync(delta: float) -> void:
	var is_awake: bool = (model as SleeperModel).is_awake()
	_blink = move_toward(_blink, 1.0 if is_awake else 0.0, delta * 5.0)
	super(delta)


func _draw() -> void:
	var sleeper: SleeperModel = model
	var size: Vector2 = model.rect.size
	var batch := PolygonBatch.new()
	var is_walking: bool = sleeper.state == SleeperModel.State.WALKING or sleeper.state == SleeperModel.State.RETURNING
	var dark: Color = _theme.stone.darkened(0.55)
	# Legs reach down into the dark, and arms swing.
	for side: float in [-1.0, 1.0]:
		var swing: float = sin(sleeper.walked * 0.045) * side * 26.0 if is_walking else 0.0
		var hip := Vector2(size.x * 0.5 + side * size.x * 0.24, size.y - 8.0)
		var knee: Vector2 = hip + Vector2(swing, 90.0)
		var sole: Vector2 = hip + Vector2(swing * 1.6, 420.0)
		batch.add_shape(OrganicShape.tapered(hip, knee, sole, LEG_WIDTH + 8.0, LEG_WIDTH + 18.0, 6), _fill(14, dark))
		batch.add_shape(OrganicShape.tapered(hip, knee, sole, LEG_WIDTH, LEG_WIDTH + 10.0, 6), _fill(14, _theme.stone.darkened(0.12)))
	_add_face(batch, sleeper, size)
	batch.draw_on(self)


func _add_face(batch: PolygonBatch, sleeper: SleeperModel, size: Vector2) -> void:
	var dark: Color = _theme.stone.darkened(0.8)
	var middle := Vector2(size.x * 0.5, size.y * 0.5)
	var look: float = signf(model.spec.travel.x)
	# Only two thin lines while it sleeps. Whoever looks closely can see them.
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = middle + Vector2(side * 46.0, -4.0)
		if _blink < 0.15:
			batch.add_polyline(_arc(eye + Vector2(0.0, -8.0), 17.0, PI * 0.18, PI * 0.82), dark, 4.0)
			continue
		batch.add(OrganicShape.ellipse(eye, Vector2(23.0, 25.0 * _blink)), dark)
		batch.add(OrganicShape.ellipse(eye, Vector2(19.5, 21.5 * _blink)), Color("fff6dc"))
		batch.add(OrganicShape.ellipse(eye + Vector2(look * 6.0, 2.0), Vector2(9.0, 11.0 * _blink)), dark)
		batch.add(OrganicShape.ellipse(eye + Vector2(look * 6.0 - 3.0, -3.0), Vector2(3.0, 3.6 * _blink)), Color.WHITE)
		batch.add_line(eye + Vector2(-20.0, -31.0 + side * 3.0), eye + Vector2(20.0, -31.0 - side * 3.0), _theme.cover, 9.0)
	var mouth: Vector2 = middle + Vector2(0.0, 42.0)
	if sleeper.state == SleeperModel.State.RISING:
		batch.add(OrganicShape.ellipse(mouth, Vector2(24.0, 19.0)), dark)
		batch.add(OrganicShape.ellipse(mouth + Vector2(0.0, 8.0), Vector2(14.0, 8.0)), Color("ff8f8f"))
	elif sleeper.is_awake():
		batch.add_polyline(_arc(mouth + Vector2(0.0, -20.0), 28.0, PI * 0.2, PI * 0.8), dark, 6.0)
	else:
		var snore: float = 0.5 + 0.5 * sin(_time * 2.0)
		batch.add(OrganicShape.ellipse(mouth, Vector2(7.0, 3.0 + 4.0 * snore)), dark)


func _arc(center: Vector2, radius: float, from: float, to: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for index: int in 11:
		line.append(center + Vector2.from_angle(lerpf(from, to, index / 10.0)) * radius)
	return line


func _fill(count: int, color: Color) -> PackedColorArray:
	var colors := PackedColorArray()
	colors.resize(count)
	colors.fill(color)
	return colors

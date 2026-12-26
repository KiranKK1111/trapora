class_name LauncherView
extends PieceView
## A round plate on a coiled spring, in a brass frame. All of them look alike, whatever they do.

const BRASS := Color("d9a441")
const PLATE := Color("ff5a4a")
const EDGE := FoodPainter.OUTLINE

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_glow = _create_glow(Vector2(model.rect.size.x * 0.5, 0.0), 210.0, Color("ffb45a"), 0.3)
	add_child(_glow)


func _draw() -> void:
	var launcher: LauncherModel = model
	var width: float = model.rect.size.x
	var foot: float = model.rect.size.y
	var lift: float = 22.0 + sin(_time * 3.0) * 1.2
	var shake: float = 0.0
	if launcher.state == LauncherModel.State.LOADED:
		lift = lerpf(22.0, 5.0, minf(launcher.time * 9.0, 1.0))
		shake = sin(_time * 70.0) * 2.2 * minf(launcher.time * 3.0, 1.0)
	elif launcher.state == LauncherModel.State.FIRED:
		lift = 22.0 + 52.0 * exp(-launcher.time * 7.0) * cos(launcher.time * 26.0)
	var batch := PolygonBatch.new()
	var top := Vector2(width * 0.5 + shake, foot - 8.0 - lift)
	var coil := PackedVector2Array()
	for index: int in 9:
		coil.append(Vector2(width * 0.5 + (20.0 if index % 2 == 0 else -20.0) + shake * index / 8.0, lerpf(foot - 9.0, top.y + 6.0, index / 8.0)))
	batch.add_polyline(coil, EDGE, 10.0)
	batch.add_polyline(coil, Color("cfd6e8"), 5.0)
	batch.add(_plank(Vector2(width * 0.5, foot - 4.0), Vector2(width * 0.56, 10.0)), EDGE)
	batch.add(_plank(Vector2(width * 0.5, foot - 4.0), Vector2(width * 0.56 - 3.0, 7.0)), BRASS.darkened(0.2))
	batch.add_line(Vector2(6.0, foot - 8.5), Vector2(width - 6.0, foot - 8.5), BRASS.lightened(0.45), 2.4)
	batch.add(OrganicShape.ellipse(top, Vector2(width * 0.47, 12.0)), EDGE)
	batch.add(OrganicShape.ellipse(top - Vector2(0.0, 1.0), Vector2(width * 0.47 - 3.5, 8.8)), PLATE.darkened(0.12))
	batch.add(OrganicShape.ellipse(top - Vector2(0.0, 3.0), Vector2(width * 0.38, 5.4)), PLATE.lightened(0.18))
	# Three arrows run upwards and promise a lot.
	for index: int in 3:
		var share: float = fposmod(_time * 0.9 + index / 3.0, 1.0)
		var at: Vector2 = top - Vector2(0.0, 26.0 + share * 60.0)
		var color := Color(1.0, 0.85, 0.45, sin(share * PI) * 0.85)
		batch.add_line(at + Vector2(-13.0, 8.0), at + Vector2(1.0, -3.0), color, 6.0)
		batch.add_line(at + Vector2(13.0, 8.0), at + Vector2(-1.0, -3.0), color, 6.0)
	batch.draw_on(self)


func _plank(center: Vector2, half: Vector2) -> PackedVector2Array:
	return PackedVector2Array([center + Vector2(-half.x + 7.0, -half.y), center + Vector2(half.x - 7.0, -half.y), center + Vector2(half.x, half.y), center + Vector2(-half.x, half.y)])

class_name LauncherView
extends PieceView
## A padded plate on a steel spring, in a brass frame. All of them look alike, whatever they do.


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
	Sculpture.draw_shadow(self, Vector2(width * 0.5, foot), width * 0.5)
	Sculpture.draw(self, &"plates", 1, Transform2D(0.0, Vector2(width * 0.55, width * 0.42), 0.0, Vector2(width * 0.5, foot - 6.0)), 1.0)
	var height: float = maxf(foot - 10.0 - top.y, 2.0)
	Sculpture.draw(self, &"coil", 0, Transform2D(0.0, Vector2(52.0, height / 1.5), 0.0, Vector2(width * 0.5, foot - 9.0)), 1.0)
	Sculpture.draw(self, &"plates", 0, Transform2D(shake * 0.01, Vector2(width * 0.49, width * 0.42), 0.0, top), 1.0)
	# Three arrows run upwards and promise a lot.
	for index: int in 3:
		var share: float = fposmod(_time * 0.9 + index / 3.0, 1.0)
		var at: Vector2 = top - Vector2(0.0, 26.0 + share * 60.0)
		var color := Color(1.0, 0.85, 0.45, sin(share * PI) * 0.85)
		batch.add_line(at + Vector2(-13.0, 8.0), at + Vector2(1.0, -3.0), color, 6.0)
		batch.add_line(at + Vector2(13.0, 8.0), at + Vector2(-1.0, -3.0), color, 6.0)
	batch.draw_on(self)

class_name BoltView
extends PieceView
## A scorched place on the ground. It glows, it hums, and then the sky answers.

const LIGHT := Lightning.LIGHT

var _glow: Sprite2D


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	z_index = 1
	_glow = _create_glow(Vector2(model.rect.size.x * 0.5, model.rect.size.y - 8.0), 330.0, LIGHT, 0.7)
	add_child(_glow)


func _draw() -> void:
	var bolt: BoltModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var warning: float = bolt.get_warning()
	var batch := PolygonBatch.new()
	_glow.modulate.a = warning
	batch.add(OrganicShape.ellipse(foot, Vector2(34.0, 6.0), 0.0, 22), Color(0.05, 0.03, 0.1, 0.55))
	batch.add(OrganicShape.ellipse(foot, Vector2(24.0, 4.0), 0.0, 20), Color(LIGHT.lerp(Color("ff8a3a"), 1.0 - warning), 0.25 + 0.65 * warning))
	if bolt.is_striking():
		var top := Vector2(foot.x, minf(-position.y - 40.0, 0.0) if model.spec.cells.position.y == 0 else 0.0)
		Lightning.add(batch, top, foot, _time)
		batch.add(OrganicShape.ellipse(foot, Vector2(50.0, 9.0), 0.0, 26), Color(1.0, 1.0, 0.92, 0.85))
	elif warning > 0.0:
		batch.add(PackedVector2Array([foot + Vector2(-23.0, 0.0), foot + Vector2(-23.0, -model.rect.size.y), foot + Vector2(23.0, -model.rect.size.y), foot + Vector2(23.0, 0.0)]), Color(LIGHT, 0.05 + 0.13 * warning))
		for index: int in 5:
			var at: Vector2 = foot + Vector2(sin(_time * 37.0 + index * 9.0) * 26.0, -fposmod(_time * 260.0 + index * 31.0, 90.0) * warning)
			batch.add_line(at, at + Vector2(3.0 * (1.0 if index % 2 == 0 else -1.0), -9.0), LIGHT, 2.0)
	batch.draw_on(self)

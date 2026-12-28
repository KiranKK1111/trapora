class_name WatcherView
extends PieceView
## A stone face as tall as a house. When it opens its eyes, two beams search the ground.

const UNIT: float = 58.0
const EYES: Array[Vector2] = [Vector2(-24.0, -110.0), Vector2(24.0, -110.0)]


func _draw() -> void:
	var watcher: WatcherModel = model
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var share: float = watcher.get_share()
	var open: float = 1.0 if share >= WatcherModel.AWAKE else clampf(inverse_lerp(WatcherModel.WAKING, WatcherModel.AWAKE, share), 0.0, 1.0)
	if share < 0.06:
		open = 1.0 - share / 0.06
	var batch := PolygonBatch.new()
	if watcher.is_awake():
		_add_beams(batch, foot)
	batch.draw_on(self)
	Sculpture.draw_shadow(self, foot, 62.0)
	var place := Transform2D(0.0, foot + Vector2(0.0, 4.0))
	Sculpture.draw(self, &"statue", 0, place, UNIT, _get_stone(0.4))
	if open > 0.02:
		Sculpture.draw(self, &"statue", 1, place, UNIT, Color(_get_stone(0.4), open))
		for eye: Vector2 in EYES:
			var size: float = 74.0 if watcher.is_awake() else 40.0
			draw_texture_rect(Sculpture.SOFT, Rect2(foot + eye - Vector2.ONE * size * 0.5, Vector2.ONE * size), false, Color(1.0, 0.3, 0.12, open * (0.8 if watcher.is_awake() else 0.35)))
	elif share > 0.06:
		# Sand trickles down while it sleeps.
		for index: int in 5:
			var life: float = fposmod(_time * 0.6 + index * 0.2, 1.0)
			draw_circle(foot + Vector2(-34.0 + index * 17.0, -140.0 + 130.0 * life * life), 1.6, Color(_theme.stone.lightened(0.5), 0.7 * (1.0 - life)))


func _add_beams(batch: PolygonBatch, foot: Vector2) -> void:
	var reach: float = model.spec.reach
	var pulse: float = 0.13 + 0.05 * sin(_time * 18.0)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = foot + EYES[0 if side < 0.0 else 1]
		batch.add(PackedVector2Array([eye + Vector2(0.0, -8.0), foot + Vector2(side * reach, -190.0), foot + Vector2(side * reach, 0.0), foot + Vector2(side * 62.0, 0.0), eye + Vector2(0.0, 8.0)]), Color(1.0, 0.3, 0.2, pulse))
	batch.add_line(foot + Vector2(-reach, -2.0), foot + Vector2(reach, -2.0), Color(1.0, 0.35, 0.25, 0.5), 5.0)

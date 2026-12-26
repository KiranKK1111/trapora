class_name WatcherView
extends PieceView
## A stone face as tall as a house. When it opens its eyes, two beams search the ground.

const EDGE := FoodPainter.OUTLINE
const EYES: Array[Vector2] = [Vector2(-23.0, -112.0), Vector2(23.0, -112.0)]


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
	var stone: Color = _theme.stone
	var head := PackedVector2Array([Vector2(-52.0, 0.0), Vector2(-58.0, -70.0), Vector2(-50.0, -150.0), Vector2(-28.0, -174.0), Vector2(28.0, -174.0), Vector2(50.0, -150.0), Vector2(58.0, -70.0), Vector2(52.0, 0.0)])
	batch.transform = Transform2D(0.0, foot)
	batch.add(Transform2D(0.0, Vector2(1.07, 1.03), 0.0, Vector2.ZERO) * head, EDGE)
	batch.add_shape(head, OrganicShape.vertical_gradient(head, stone.lightened(0.3), stone.darkened(0.35), -174.0, 0.0))
	batch.add(PackedVector2Array([Vector2(30.0, 0.0), Vector2(36.0, -160.0), Vector2(50.0, -150.0), Vector2(58.0, -70.0), Vector2(52.0, 0.0)]), Color(0.0, 0.0, 0.05, 0.2))
	# Brow, nose and mouth, all in one long sulk.
	batch.add(PackedVector2Array([Vector2(-52.0, -130.0), Vector2(-46.0, -148.0), Vector2(46.0, -148.0), Vector2(52.0, -130.0)]), stone.darkened(0.2))
	batch.add(PackedVector2Array([Vector2(-9.0, -130.0), Vector2(9.0, -130.0), Vector2(17.0, -68.0), Vector2(-17.0, -68.0)]), stone.lightened(0.2))
	batch.add(PackedVector2Array([Vector2(3.0, -130.0), Vector2(9.0, -130.0), Vector2(17.0, -68.0), Vector2(5.0, -68.0)]), stone.darkened(0.25))
	batch.add(OrganicShape.ellipse(Vector2(0.0, -40.0), Vector2(25.0, 5.0 + 10.0 * open), 0.0, 20), EDGE)
	for eye: Vector2 in EYES:
		batch.add(OrganicShape.ellipse(eye, Vector2(17.0, 12.0), 0.0, 22), EDGE)
		if open > 0.02:
			batch.add(OrganicShape.ellipse(eye, Vector2(14.5, 10.5 * open), 0.0, 20), Color("ff4a3a") if watcher.is_awake() else Color("ffd86a"))
			batch.add(OrganicShape.ellipse(eye, Vector2(4.5, 8.5 * open), 0.0, 12), Color("fffbe0") if watcher.is_awake() else EDGE)
		if open < 0.98:
			batch.add_line(eye + Vector2(-14.0, 2.0 - 11.0 * open), eye + Vector2(14.0, 2.0 - 11.0 * open), stone.darkened(0.3), 5.0)
	for patch: Vector3 in [Vector3(-34.0, -172.0, 17.0), Vector3(8.0, -176.0, 21.0), Vector3(-46.0, -10.0, 13.0), Vector3(42.0, -14.0, 15.0)]:
		batch.add(OrganicShape.ellipse(Vector2(patch.x, patch.y), Vector2(patch.z, patch.z * 0.45), 0.0, 16), _theme.cover)
	if open == 0.0:
		for index: int in 3:
			var life: float = fposmod(_time * 0.5 + index * 0.33, 1.0)
			var at := Vector2(42.0 + 34.0 * life, -178.0 - 60.0 * life)
			var size: float = 5.0 + 6.0 * life
			batch.add_polyline(PackedVector2Array([at + Vector2(-size, -size), at + Vector2(size, -size), at + Vector2(-size, size), at + Vector2(size, size)]), Color(1.0, 1.0, 1.0, 0.9 * (1.0 - life)), 3.2)
	batch.draw_on(self)


func _add_beams(batch: PolygonBatch, foot: Vector2) -> void:
	var reach: float = model.spec.reach
	var pulse: float = 0.13 + 0.05 * sin(_time * 18.0)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = foot + EYES[0 if side < 0.0 else 1]
		batch.add(PackedVector2Array([eye + Vector2(0.0, -8.0), foot + Vector2(side * reach, -190.0), foot + Vector2(side * reach, 0.0), foot + Vector2(side * 62.0, 0.0), eye + Vector2(0.0, 8.0)]), Color(1.0, 0.3, 0.2, pulse))
	batch.add_line(foot + Vector2(-reach, -2.0), foot + Vector2(reach, -2.0), Color(1.0, 0.35, 0.25, 0.5), 5.0)

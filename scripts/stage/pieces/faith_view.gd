class_name FaithView
extends PieceView
## A bridge of light. Before the first step there is only a sparkle now and then.

const APPEAR_TIME: float = 0.35
const BANDS: Array[Color] = [Color("ff8fa8"), Color("ffd07a"), Color("fff6a0"), Color("9af0b0"), Color("9ac8ff"), Color("d0a8ff")]


func _draw() -> void:
	var time: float = (model as FaithModel).time
	var size: Vector2 = model.rect.size
	var batch := PolygonBatch.new()
	var shown: float = clampf(time / APPEAR_TIME, 0.0, 1.0)
	if shown > 0.0:
		var half: float = size.x * 0.5 * shown
		for band: int in BANDS.size():
			batch.add_line(Vector2(size.x * 0.5 - half, 3.0 + band * 4.6), Vector2(size.x * 0.5 + half, 3.0 + band * 4.6), Color(BANDS[band], 0.85 - 0.08 * band), 5.2)
		batch.add_line(Vector2(size.x * 0.5 - half, 1.0), Vector2(size.x * 0.5 + half, 1.0), Color.WHITE, 3.0)
	for index: int in int(size.x / 60.0):
		var life: float = fposmod(_time * 0.6 + index * 0.41, 1.0)
		var at := Vector2((index + 0.5) * 60.0 + 14.0 * sin(index * 5.0), 9.0 + 7.0 * sin(index * 3.0))
		var strength: float = maxf(sin(life * TAU), 0.0) * (0.35 + 0.65 * shown)
		if strength > 0.0:
			batch.add(SwapperView.create_star(at, 7.0 * strength + 3.0, _time), Color(1.0, 1.0, 0.85, strength))
	batch.draw_on(self)

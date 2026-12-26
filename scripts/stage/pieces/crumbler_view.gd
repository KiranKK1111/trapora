class_name CrumblerView
extends PieceView
## Loose stones. They shake under a visitor, fall apart and grow back.

const STONES: int = 4
const FALL_TIME: float = 0.7
const REGROW_TIME: float = 0.35


func _draw() -> void:
	var crumbler: CrumblerModel = model
	var batch := PolygonBatch.new()
	var width: float = model.rect.size.x / STONES
	var height: float = model.rect.size.y
	for index: int in STONES:
		var place := Vector2((index + 0.5) * width, height * 0.5)
		var turn: float = 0.0
		var size: float = 1.0
		var alpha: float = 1.0
		match crumbler.state:
			CrumblerModel.State.SHAKING:
				place += Vector2(sin(_time * 70.0 + index * 2.1), cos(_time * 83.0 + index)) * (1.0 + crumbler.time * 5.0)
			CrumblerModel.State.GONE:
				var left: float = CrumblerModel.GONE_TIME - crumbler.time
				if left < REGROW_TIME:
					size = 1.0 - maxf(left, 0.0) / REGROW_TIME
					alpha = size
				else:
					var fall: float = maxf(crumbler.time - index % 2 * 0.06, 0.0)
					place += Vector2((index - 1.5) * 26.0 * fall, 900.0 * fall * fall)
					turn = (index - 1.5) * fall * 3.0
					alpha = clampf(1.0 - fall / FALL_TIME, 0.0, 1.0)
		if alpha > 0.0:
			_add_stone(batch, place, Vector2(width, height), turn, size, alpha, index)
	batch.draw_on(self)


func _add_stone(batch: PolygonBatch, place: Vector2, area: Vector2, turn: float, size: float, alpha: float, index: int) -> void:
	batch.transform = Transform2D(turn, Vector2.ONE * size, 0.0, place)
	var half: Vector2 = area * 0.5
	var low: float = half.y - 3.0 - index * 5 % 7
	var body := PackedVector2Array([Vector2(-half.x + 1.0, -half.y + 1.0), Vector2(half.x - 1.0, -half.y + 1.0), Vector2(half.x - 2.0, low - 7.0),
			Vector2(half.x - 9.0, low), Vector2(-half.x + 8.0, low + 2.0), Vector2(-half.x + 2.0, low - 9.0)])
	batch.add_shape(body, OrganicShape.vertical_gradient(body, Color(_theme.stone.lightened(0.28), alpha), Color(_theme.stone.darkened(0.25), alpha), -half.y, half.y))
	batch.add_line(Vector2(-half.x + 2.0, -half.y + 1.5), Vector2(half.x - 2.0, -half.y + 1.5), Color(_theme.stone.lightened(0.6), alpha), 3.0)
	# Cracks tell the player that this will not hold.
	var crack := PackedVector2Array([Vector2(-3.0 + index, -half.y + 4.0), Vector2(3.0, -4.0), Vector2(-2.0, 2.0), Vector2(4.0, low - 3.0)])
	batch.add_polyline(crack, Color(_theme.body_bottom, alpha), 2.2)

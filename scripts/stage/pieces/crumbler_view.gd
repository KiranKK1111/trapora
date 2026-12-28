class_name CrumblerView
extends PieceView
## Loose stones. They shake under a visitor, fall apart and grow back.

const STONES: int = 4
const FALL_TIME: float = 0.7
const REGROW_TIME: float = 0.35


func _draw() -> void:
	var crumbler: CrumblerModel = model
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
			var cell: int = posmod(index + model.spec.cells.position.x, STONES)
			Sculpture.draw(self, &"stones", cell, Transform2D(turn, Vector2(width * 1.02, height / 0.86) * size, 0.0, place), 1.0, Color(_get_stone(0.25), alpha))

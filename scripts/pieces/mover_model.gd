class_name MoverModel
extends PieceModel
## A platform that glides back and forth.

var _time: float


func reset() -> void:
	_time = spec.period * 0.1 * spec.phase * 0.01
	_place()


func step(_player: PlayerProbe, delta: float) -> void:
	_time += delta
	_place()


func copy_state(from: PieceModel) -> void:
	_time = (from as MoverModel)._time
	_place()


func is_solid() -> bool:
	return true


func get_state_key() -> int:
	return int(fposmod(_time, spec.period * 0.1) * 8.0)


func _place() -> void:
	rect = Playfield.to_pixels(spec.cells)
	rect.size.y = Playfield.CELL * 0.6
	rect.position += Vector2(spec.travel * Playfield.CELL) * (0.5 - 0.5 * cos(TAU * _time / (spec.period * 0.1)))

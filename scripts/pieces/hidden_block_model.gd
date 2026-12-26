class_name HiddenBlockModel
extends PieceModel
## A block nobody can see until a head hits it from below.

var is_revealed: bool


func reset() -> void:
	is_revealed = false
	rect = Playfield.to_pixels(spec.cells)


func step(_player: PlayerProbe, _delta: float) -> void:
	pass


func copy_state(from: PieceModel) -> void:
	is_revealed = (from as HiddenBlockModel).is_revealed


func is_solid() -> bool:
	return is_revealed


func catches_head() -> bool:
	return not is_revealed


func bump() -> void:
	if not is_revealed:
		is_revealed = true
		event = &"reveal"
		reward = &"surprise"


func get_state_key() -> int:
	return int(is_revealed)

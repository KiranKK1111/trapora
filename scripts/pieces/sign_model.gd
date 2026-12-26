class_name SignModel
extends PieceModel
## A signpost. The variant names its text. It does nothing at all, except lie.


func reset() -> void:
	rect = Playfield.to_pixels(spec.cells)


func step(_player: PlayerProbe, _delta: float) -> void:
	pass


func copy_state(_from: PieceModel) -> void:
	pass

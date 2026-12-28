class_name HopperView
extends FoeView
## A poison frog in warning colours. It sinks low just before it hops.

const UNIT: float = 34.0


func _draw() -> void:
	var hopper: HopperModel = model
	if hopper.hop > 0.0 and opening < 0.0:
		# Up with the head first, and down again.
		_draw_body(&"frog", 3, UNIT, hopper.facing, Vector2.ONE, 6.0, -hopper.facing * 0.45 * cos(minf(hopper.hop, 1.0) * PI))
		return
	_draw_shadow(27.0)
	var breath: float = sin(_time * 6.0)
	_draw_body(&"frog", 1 if breath > 0.0 else 0, UNIT, hopper.facing, Vector2(1.0 + 0.02 * breath, 1.0 - 0.03 * breath))

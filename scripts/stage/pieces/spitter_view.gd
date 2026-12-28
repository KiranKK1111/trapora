class_name SpitterView
extends FoeView
## A flytrap with full cheeks. It swells up before it spits.

const UNIT: float = 34.0
const SWELL_TIME: float = 0.5


func _draw() -> void:
	var spitter: SpitterModel = model
	if spitter.has_seed():
		var center: Vector2 = spitter.get_seed().get_center() - model.rect.position
		Sculpture.draw(self, &"burr", int(spitter.since_shot * 12.0) % 4, Transform2D(-spitter.since_shot * 2.0, center), 19.0)
	var left: float = spitter.spec.period * 0.1 - spitter.since_shot
	var swell: float = clampf(1.0 - left / SWELL_TIME, 0.0, 1.0)
	var recoil: float = clampf(1.0 - spitter.since_shot / 0.2, 0.0, 1.0)
	_draw_shadow(24.0)
	var cell: int = 0
	if recoil > 0.0:
		cell = 3
	elif swell > 0.0:
		cell = 2 if swell > 0.5 else 1
	if opening >= 0.0:
		cell = 3 if opening > 0.5 else 2
	_draw_body(&"snapper", cell, UNIT, 1.0, Vector2(1.0 + swell * 0.06 - recoil * 0.05, 1.0 - swell * 0.03 + recoil * 0.06), 0.0, 0.02 * sin(_time * 2.0) - 0.1 * recoil)

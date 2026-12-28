class_name MimicView
extends FoeView
## A fruit that turns out to have teeth. Until it wakes up it looks exactly like [FoodView].

const LEG := Color("4a2416")

var _glow: Sprite2D


func _ready() -> void:
	_glow = _create_glow(FoodModel.SIZE * 0.5, 170.0, Color("ffe08a"), 0.4)
	add_child(_glow)


func _draw() -> void:
	var mimic: MimicModel = model
	var middle: Vector2 = MimicModel.SIZE * 0.5
	_glow.visible = mimic.state == MimicModel.State.CALM
	if mimic.state == MimicModel.State.CALM:
		var beat: float = sin(_time * 3.2)
		FoodPainter.draw(self, mimic.spec.variant, middle + Vector2(0.0, beat * 4.0), 1.05 + beat * 0.04)
		return
	var is_waking: bool = mimic.state == MimicModel.State.WAKING
	var shake: float = sin(_time * 60.0) * 3.0 if is_waking else 0.0
	var foot := Vector2(middle.x, model.rect.size.y)
	_draw_shadow(20.0)
	# Thin legs, like those of a crab.
	for index: int in 6:
		var side: float = -1.0 if index % 2 == 0 else 1.0
		@warning_ignore("integer_division")
		var pair: int = index / 2
		var step: float = sin(_time * 24.0 + pair * 2.1 + side) * 5.0
		var knee: Vector2 = foot + Vector2(side * (15.0 + pair * 5.0) + step * 0.5, -17.0 - pair * 3.0)
		draw_polyline(PackedVector2Array([foot + Vector2(side * 8.0, -13.0), knee, foot + Vector2(side * (17.0 + pair * 7.0) + step, 1.0)]), LEG.lightened(0.08 * pair), 3.6, true)
	var flat := Vector2(1.3, 0.3) if mimic.is_squashed else Vector2.ONE
	var place := Transform2D(0.05 * sin(_time * 20.0), flat, 0.0, middle + Vector2(shake, -4.0) if not mimic.is_squashed else foot)
	FoodPainter.draw_at(self, mimic.spec.variant, place * Transform2D(0.0, Vector2.ONE * 1.15, 0.0, Vector2.ZERO))
	# The mouth snaps open and shut.
	Sculpture.draw(self, &"food", FoodPainter.MAW_OPEN if sin(_time * 22.0) > 0.0 else FoodPainter.MAW_SHUT, place * Transform2D(0.0, Vector2(mimic.facing * 3.0, 6.0)), 21.0)

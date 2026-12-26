class_name MimicView
extends FoeView
## A fruit that turns out to have teeth. Until it wakes up it looks exactly like [FoodView].

const OUTLINE := FoodPainter.OUTLINE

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
	_begin_body()
	for side: float in [-1.0, 1.0]:
		var swing: float = sin(_time * 20.0) * side * 9.0
		draw_line(Vector2(side * 7.0, -4.0), Vector2(side * 8.0 + swing, 6.0), OUTLINE, 5.0, true)
		draw_colored_polygon(OrganicShape.ellipse(Vector2(side * 8.0 + swing + mimic.facing * 3.0, 6.0), Vector2(7.0, 3.6), 0.0, 12), OUTLINE)
	draw_set_transform(Vector2.ZERO)
	if mimic.is_squashed:
		_begin_body()
	else:
		FoodPainter.draw(self, mimic.spec.variant, middle + Vector2(shake, -4.0), 1.15)
		draw_set_transform(middle + Vector2(shake + mimic.facing * 3.0, -4.0))
	# The mouth snaps open and shut.
	var open: float = 5.0 + 5.0 * absf(sin(_time * 11.0))
	draw_colored_polygon(OrganicShape.ellipse(Vector2(0.0, 7.0), Vector2(13.0, open), 0.0, 20), OUTLINE)
	for index: int in 4:
		var x: float = -9.0 + index * 6.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, 7.0 - open * 0.8), Vector2(x + 3.0, 7.0 - open * 0.8), Vector2(x, 9.0 - open * 0.2)]), Color.WHITE)
	for side: float in [-1.0, 1.0]:
		_draw_eye(Vector2(side * 7.0, -6.0), 5.0, Vector2(mimic.facing, 0.2), true, side)
	draw_set_transform(Vector2.ZERO)

class_name FlyerView
extends FoeView
## A plump moth with glowing wings.


func _ready() -> void:
	add_child(_create_glow(FlyerModel.SIZE * 0.5, 130.0, _theme.door_rim, 0.28))


func _draw() -> void:
	var flyer: FlyerModel = model
	var side: float = flyer.facing
	_begin_body()
	var beat: float = sin(_time * 24.0)
	for wing: float in [-1.0, 1.0]:
		var root := Vector2(wing * 3.0, -22.0)
		var upper: PackedVector2Array = OrganicShape.ellipse(root + Vector2(wing * 19.0, -9.0 - beat * 9.0), Vector2(20.0, 11.0), wing * (-0.45 - beat * 0.4), 18)
		var lower: PackedVector2Array = OrganicShape.ellipse(root + Vector2(wing * 13.0, 6.0 - beat * 4.0), Vector2(12.0, 7.5), wing * (0.4 - beat * 0.3), 16)
		_draw_solid(lower, _theme.door_rim, _theme.mushroom.darkened(0.2), -30.0, -6.0)
		_draw_solid(upper, _theme.door_core, _theme.mushroom, -44.0, -12.0)
		draw_circle(root + Vector2(wing * 23.0, -11.0 - beat * 10.0), 4.0, _theme.thorn_base, true, -1.0, true)
	var body: PackedVector2Array = OrganicShape.ellipse(Vector2(0.0, -17.0), Vector2(11.0, 16.0), side * 0.25, 20)
	_draw_solid(body, _theme.thorn_tip, _theme.thorn_base, -32.0, -2.0)
	for eye: float in [-1.0, 1.0]:
		var at := Vector2(side * 5.0 + eye * 5.0, -25.0)
		draw_line(at, at + Vector2(eye * 6.0 + side * 3.0, -13.0), _theme.thorn_base, 2.2, true)
		_draw_eye(at, 4.4, Vector2(side, 0.0), true, eye)
	draw_set_transform(Vector2.ZERO)

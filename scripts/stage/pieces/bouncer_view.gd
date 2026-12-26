class_name BouncerView
extends PieceView
## A springy mushroom.

const SPOTS: Array[Vector3] = [Vector3(-34.0, -14.0, 7.0), Vector3(-8.0, -29.0, 9.0), Vector3(24.0, -19.0, 8.0), Vector3(43.0, -7.0, 5.0)]


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	add_child(_create_glow(Vector2(model.rect.size.x * 0.5, 14.0), 230.0, theme.mushroom, 0.3))


func _draw() -> void:
	var bouncer: BouncerModel = model
	var swing: float = exp(-bouncer.since_bounce * 5.0) * cos(bouncer.since_bounce * 24.0)
	var squash := Vector2(1.0 + swing * 0.22, 1.0 - swing * 0.42) + Vector2(0.012, -0.012) * sin(_time * 2.2)
	var size: Vector2 = model.rect.size
	var foot := Vector2(size.x * 0.5, size.y)
	draw_set_transform(foot, 0.0, squash)
	var stem: PackedVector2Array = OrganicShape.tapered(Vector2(0.0, 2.0), Vector2(3.0, -14.0), Vector2(0.0, -30.0), 44.0, 30.0)
	draw_polygon(stem, OrganicShape.vertical_gradient(stem, Color("e9d9c8"), Color("9c8494"), -30.0, 0.0))
	var half: float = size.x * 0.5 + 5.0
	var cap := PackedVector2Array()
	for index: int in 25:
		var angle: float = PI + PI * index / 24.0
		cap.append(Vector2(cos(angle) * half, -20.0 + sin(angle) * (size.y - 18.0)))
	for index: int in 9:
		cap.append(Vector2(half - half * 2.0 * index / 8.0, -19.0 + sin(PI * index / 8.0) * 7.0))
	draw_polygon(cap, OrganicShape.vertical_gradient(cap, _theme.mushroom.lightened(0.3), _theme.mushroom.darkened(0.28), -size.y, -14.0))
	for spot: Vector3 in SPOTS:
		draw_colored_polygon(OrganicShape.ellipse(Vector2(spot.x, spot.y - 13.0), Vector2(spot.z, spot.z * 0.62), spot.x * 0.008, 16), Color(1.0, 0.97, 0.88, 0.92))
	draw_arc(Vector2(0.0, -20.0), half - 7.0, PI * 1.12, PI * 1.45, 14, Color(1.0, 1.0, 1.0, 0.4), 4.0, true)
	draw_set_transform(Vector2.ZERO)

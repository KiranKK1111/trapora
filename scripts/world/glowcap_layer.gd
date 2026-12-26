class_name GlowcapLayer
extends SceneryLayer
## Giant mushrooms that light up a cave.

@export var glow: Color = Color.TRANSPARENT
@export var tallest: float = 480.0
@export var spacing: float = 420.0


func _draw_scenery() -> void:
	var x: float = 0.0
	while x < WIDTH:
		_draw_glowcap(x, tallest * _rng.randf_range(0.45, 1.0))
		x += spacing * _rng.randf_range(0.55, 1.35)
	_draw_base()


func _draw_glowcap(x: float, height: float) -> void:
	var top := Vector2(x + _rng.randf_range(-40.0, 40.0), 880.0 - height)
	var half: float = height * _rng.randf_range(0.26, 0.36)
	_draw_gradient(OrganicShape.tapered(Vector2(x, 890.0), Vector2(x, 880.0 - height * 0.5), top, height * 0.16, height * 0.08, 14), 600.0)
	var cap := PackedVector2Array()
	for index: int in 25:
		var angle: float = PI + PI * index / 24.0
		cap.append(top + Vector2(cos(angle) * half, sin(angle) * half * 0.72))
	for index: int in 11:
		cap.append(top + Vector2(half - half * 2.0 * index / 10.0, sin(PI * index / 10.0) * half * 0.18))
	_batch.add_shape(cap, OrganicShape.vertical_gradient(cap, color.lerp(glow, 0.45), color, top.y - half * 0.7, top.y + 10.0))
	# The light comes from below the cap.
	for ring: int in 3:
		_batch.add(OrganicShape.ellipse(top + Vector2(0.0, half * 0.1), Vector2(half * (0.92 - ring * 0.2), half * (0.2 - ring * 0.05))), Color(glow, glow.a * 0.38))
	for index: int in 5:
		var spot := Vector2(_rng.randf_range(-0.62, 0.62), _rng.randf_range(-0.5, -0.2))
		_batch.add(OrganicShape.ellipse(top + spot * half, Vector2(half * 0.09, half * 0.06), spot.x * 0.6, 16), Color(glow, glow.a * 0.85))

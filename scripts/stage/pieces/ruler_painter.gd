class_name RulerPainter
extends RefCounted
## What all rulers have in common: hearts above the head, an arrow when the moment has come, and dizzy stars.

const EDGE := Color("1c1028")
const GOLD := Color("ffcf4a")
const HEARTS: int = 3


## Points at the head of a ruler that can be hurt now.
static func add_arrow(batch: PolygonBatch, tip: Vector2) -> void:
	for look: Vector2 in [Vector2(1.0, 0.0), Vector2(0.72, -4.0)]:
		var color: Color = EDGE if look.y == 0.0 else Color("fff08a")
		var at: Vector2 = tip + Vector2(0.0, look.y)
		batch.add(PackedVector2Array([at + Vector2(-25.0, -24.0) * look.x, at, at + Vector2(25.0, -24.0) * look.x]), color)
		batch.add_line(at + Vector2(0.0, -20.0), at + Vector2(0.0, -46.0 * maxf(look.x, 0.88)), color, 20.0 * look.x)


static func add_health(batch: PolygonBatch, center: Vector2, health: int) -> void:
	for index: int in HEARTS:
		var at: Vector2 = center + Vector2((index - (HEARTS - 1) * 0.5) * 34.0, 0.0)
		var is_left: bool = index < health
		for part: Vector3 in [Vector3(12.5, 0.0, 0.0), Vector3(9.5, 1.0, 0.0)]:
			var color: Color = EDGE if part.y == 0.0 else (Color("ff4f6a") if is_left else Color("4a3a56"))
			for half: float in [-1.0, 1.0]:
				batch.add(OrganicShape.ellipse(at + Vector2(half * 5.6, -4.0), Vector2.ONE * part.x * 0.64, 0.0, 14), color)
			batch.add(PackedVector2Array([at + Vector2(-part.x, -1.0), at + Vector2(part.x, -1.0), at + Vector2(0.0, part.x * 1.05)]), color)


static func add_stars(batch: PolygonBatch, center: Vector2, width: float, time: float) -> void:
	for index: int in 5:
		var angle: float = time * 4.4 + TAU * index / 5.0
		batch.add(SwapperView.create_star(center + Vector2(cos(angle) * width, sin(angle) * 15.0), 13.0, angle), GOLD)


static func add_shadow(batch: PolygonBatch, middle: float, floor_y: float, half: float, height: float) -> void:
	batch.add(OrganicShape.ellipse(Vector2(middle, floor_y), Vector2(half, 9.0) * clampf(1.2 - height / 700.0, 0.35, 1.0), 0.0, 24), Color(0.02, 0.0, 0.06, 0.45))


static func add_cross(batch: PolygonBatch, eye: Vector2, size: float) -> void:
	batch.add_line(eye + Vector2(-size, -size), eye + Vector2(size, size), EDGE, size * 0.55)
	batch.add_line(eye + Vector2(-size, size), eye + Vector2(size, -size), EDGE, size * 0.55)

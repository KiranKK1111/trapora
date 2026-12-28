class_name CrusherView
extends PieceView
## A carved temple block. All of them sleep, some only pretend to.

const CHAIN: float = 900.0


func _draw() -> void:
	var crusher: CrusherModel = model
	var size: Vector2 = model.rect.size
	var is_awake: bool = crusher.state != CrusherModel.State.SLEEPING
	var home: float = model.spec.cells.position.y * Playfield.CELL - position.y
	var batch := PolygonBatch.new()
	var iron := Color("4a4a50")
	for side: float in [0.25, 0.75]:
		for link: int in 34 + ceili(absf(home) / 26.0):
			var at := Vector2(size.x * side, -8.0 - link * 26.0)
			# Every other link is seen from its narrow side.
			if link % 2 == 0:
				batch.add_polyline(PackedVector2Array([at + Vector2(-5.0, -10.0), at + Vector2(-6.0, 9.0), at + Vector2(0.0, 15.0), at + Vector2(6.0, 9.0), at + Vector2(5.0, -10.0), at + Vector2(0.0, -15.0), at + Vector2(-5.0, -10.0)]), iron.darkened(0.45), 5.0)
				batch.add_polyline(PackedVector2Array([at + Vector2(6.0, 9.0), at + Vector2(5.0, -10.0), at + Vector2(0.0, -15.0)]), iron.lightened(0.35), 2.0)
			else:
				batch.add_line(at + Vector2(0.0, -16.0), at + Vector2(0.0, 16.0), iron.darkened(0.3), 6.0)
				batch.add_line(at + Vector2(1.0, -16.0), at + Vector2(1.0, 16.0), iron.lightened(0.3), 2.0)
	batch.draw_on(self)
	var cell: int = 0
	if is_awake:
		cell = 2 if crusher.is_joker() else 1
	Sculpture.draw(self, &"idol", cell, Transform2D(0.0, size * 0.5 / 0.97, 0.0, size * 0.5), 1.0, _get_stone())
	if is_awake:
		for side: float in [-1.0, 1.0]:
			var eye: Vector2 = size * Vector2(0.5 + side * 0.19, 0.44)
			draw_texture_rect(Sculpture.SOFT, Rect2(eye - Vector2.ONE * 34.0, Vector2.ONE * 68.0), false, Color(1.0, 0.55, 0.15, 0.45 + 0.1 * sin(_time * 12.0)))
